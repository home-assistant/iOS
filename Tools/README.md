# Tools Directory

This directory contains scripts and tools used for development and maintenance of the Home Assistant iOS app.

## Python Scripts

### detect_unused_strings.py

Detects unused localization strings in the codebase.

**Usage:**
```bash
python3 Tools/detect_unused_strings.py
```

**What it does:**
1. Parses `Sources/Shared/Resources/Swiftgen/Strings.swift` to extract all L10n properties and their corresponding Localizable keys
2. Checks for usage of L10n properties in Swift source code, by their full path or through another name for an L10n enum (a typealias or a constant)
3. Double-checks for direct usage of Localizable keys in the codebase
4. Reports unused strings that can be safely removed

**Exit codes:**
- `0`: No unused strings found
- `1`: Unused strings detected (normal for reporting)

### watch_strings.py

Cuts the watch app's own `Localizable.strings` and `Frontend.strings`, in `Sources/WatchApp/Resources`,
out of the app's: only the strings its code uses, in every language. The app's files are too large for
the App Store's 75 MB limit on watch apps. `fastlane lint` and the CI lint job run it with `--check`, and
`fastlane update_strings` runs it after a download.

**Usage:**
```bash
python3 Tools/watch_strings.py          # Write the files again
python3 Tools/watch_strings.py --check  # Only fail when a string is missing
```

**What it does:**
1. Reads from the Xcode project which Swift files the watch targets compile
2. Collects the `L10n` and `FrontendStrings` accessors and the keys those files use
   (`NOT_SHOWN` lists the shared code whose strings the watch never shows)
3. Copies those strings from the app's files, in every language

**Exit codes:**
- `0`: The watch app has every string it uses
- `1`: Strings are missing, listed on stderr

### check_test_isolation.py

Checks that every Swift Testing file under `Tests/` that assigns to `Current` carries
`.sharedState` or `.isolatedEnvironment` (from `SharedTesting`). Swift Testing runs suites in
parallel in one process, and `.serialized` only keeps the tests of one suite apart from each other.
`fastlane lint` and the CI lint job run it.

**Usage:**
```bash
python3 Tools/check_test_isolation.py
```

**Exit codes:**
- `0`: Every such file declares a trait
- `1`: Offending files were listed on stderr

### xccov_to_lcov.py

Converts Xcode code coverage from an `.xcresult` bundle into an LCOV tracefile, which is
what Codecov consumes. CI runs it after `fastlane test` so pull requests get a coverage
report; the uploader's own Swift plugin cannot read Xcode result bundles reliably.

**Usage:**
```bash
python3 Tools/xccov_to_lcov.py fastlane/test_output/Tests-Unit.xcresult --lcov coverage.lcov
```

**What it does:**
1. Dumps per-line execution counts with `xcrun xccov view --archive --json`
2. Rewrites absolute source paths as repository-relative paths, dropping anything outside the repository
3. Writes an LCOV tracefile, and optionally appends a Markdown coverage summary to `--summary`

**Exit codes:**
- `0`: Coverage written
- `1`: `xccov` failed, or the bundle covered no repository sources

### diff_coverage.py

Measures how much of a pull request's own diff the unit tests cover, out of the LCOV
tracefile `xccov_to_lcov.py` writes. CI's `patch-coverage` job gates on it: below 95%, it
fails and requests changes on the pull request. When the tracefile is missing, because the
test run or the conversion failed, that job skips the gate instead of blocking on a number
it could not measure.

**Usage:**
```bash
python3 Tools/diff_coverage.py fastlane/test_output/coverage.lcov --base origin/main
```

**What it does:**
1. Reads the LCOV tracefile as per-line execution counts
2. Takes the lines the branch adds or changes from `git diff --unified=0 <base>...HEAD`
3. Keeps the changed lines that coverage marks executable, dropping ignored paths
4. Reports the covered share, a per-file table, and which changed lines no test runs

**Exit codes:**
- `0`: Coverage of the changed lines is at or above `--threshold` (default 95%)
- `1`: Coverage is below the threshold, or the tracefile is missing

### dead_code_report.py

Tells a pull request about the unused code it adds. The `Dead code` workflow builds the app for
the iOS Simulator and for Mac Catalyst into one index store, scans it with
[Periphery](https://github.com/peripheryapp/periphery) (`Tools/build_tool periphery scan`, set
up in `.periphery.yml`), and hands the JSON results to this script, which keeps the findings on
lines the pull request adds or changes and posts them as a comment. It never fails the job over
what it finds.

**Usage:**
```bash
Tools/build_tool periphery scan --format json --write-results build/periphery.json
python3 Tools/dead_code_report.py build/periphery.json --base origin/main
```

**What it does:**
1. Reads Periphery's unused declarations, properties that are assigned but never read, and
   protocols never used as a type
2. Takes the lines the branch adds or changes from `git diff --unified=0 <base>...HEAD`, as
   `diff_coverage.py` does, dropping generated code and tests
3. Prints a Markdown table of the findings on those lines, and optionally writes it to
   `--comment`, appends it to `--summary` and records `count=<n>` in `--github-output`

**Exit codes:**
- `0`: Report written, whatever it found
- `1`: `git diff` against the base failed

### persistence_changes.py

Tells a pull request that it changes what the app stores on the device, so the update from an older
version gets reviewed. The `Persistence changes` workflow writes the result to its job summary, and
`Persistence changes comment` posts it on the pull request, forks included. It never fails the job
over what it finds.

**Usage:**
```bash
python3 Tools/persistence_changes.py --base origin/main
```

**What it does:**
1. Takes the lines the branch adds or removes under `Sources` from
   `git diff --unified=0 <merge base> <head>`
2. Keeps the ones that touch the GRDB schema, the stored properties of a GRDB record, or a
   UserDefaults key, read or write
3. Prints them with what to check, and optionally writes that to `--comment`, appends it to
   `--summary` and records `count=<n>` in `--github-output`

It does not follow types: a change to a `Codable` type that is saved inside a JSON column or as
UserDefaults data, such as `MagicItem`, is not reported.

**Exit codes:**
- `0`: Report written, whatever it found
- `1`: A git command failed

### source_timestamps.py

Keeps a restored DerivedData cache incremental in CI. Xcode rebuilds a file whose modification
time differs from the one in its build database, and a fresh checkout gives every file the time
of the checkout, so a restored cache used to rebuild the whole project. `snapshot` records,
inside DerivedData, the commit that was built and every tracked file's timestamp; `restore`
puts those timestamps back on the files the current commit left unchanged, so only what
differs from the snapshot (and what depends on it) is compiled again. The CI `test` job takes
the snapshot on `main` before saving the cache, and every test job restores it after the cache
comes back. Without a snapshot both do nothing.

**Usage:**
```bash
python3 Tools/source_timestamps.py snapshot ~/Library/Developer/Xcode/DerivedData
python3 Tools/source_timestamps.py restore ~/Library/Developer/Xcode/DerivedData
```

### UpdateSwiftPackages.py

Finds and applies updates for the Swift packages `HomeAssistant.xcodeproj` depends on.
Renovate keeps the gems and GitHub Actions current but has no manager for the package
references in `project.pbxproj` or for `Package.resolved`, so the weekly
`Update Swift Packages` workflow runs this script and opens one pull request per
package that has a newer release.

**Usage:**
```bash
python3 Tools/UpdateSwiftPackages.py                  # list packages with a newer release
python3 Tools/UpdateSwiftPackages.py --apply GRDB.swift  # update one package
python3 Tools/UpdateSwiftPackages.py --apply-all      # update every outdated package
python3 Tools/UpdateSwiftPackages.py --json           # the outdated packages, for the workflow
```

The workflow applies with `--apply <name> --to <target>`, the target being what `--json`
reported, so a release that lands between discovery and the serialized update jobs does not
change what a pull request says it updates to.

**What it does:**
1. Reads every `XCRemoteSwiftPackageReference` in `project.pbxproj` and the pins in the
   workspace `Package.resolved`
2. Asks each repository for its tags with `git ls-remote` and keeps the highest stable
   semantic version; a `branch` requirement compares the branch head with the pinned revision,
   and a `revision` requirement is pinned on purpose and skipped
3. With `--apply`, sets the project's requirement to that version, updates the local packages
   under `Sources/` that pin the same dependency with `exact:` or `from:` so Xcode's package
   graph keeps unifying them, runs `xcodebuild -resolvePackageDependencies`, and regenerates the
   root `Package.resolved` mirror that CI keys its caches on

**Exit codes:**
- `0`: Listed the packages, or applied the requested updates
- `1`: Unknown package name, or the resolved pin does not match the requested version

## Shell Scripts

### BootSimulator.sh

Boots the newest available simulator of a model in the background, so that a first boot on a
CI runner (five minutes or more) overlaps the build instead of holding up the test run. The CI
test jobs call it for the devices the fastlane lanes target. It mounts the platform's runtime
first (`EnsureSimulatorRuntime.sh`) and only warns when no device can be found, since the test
lane boots the device itself anyway.

**Usage:**
```bash
Tools/BootSimulator.sh iOS "iPhone 17"
Tools/BootSimulator.sh watchOS "Apple Watch Series 12 (46mm)"
```
