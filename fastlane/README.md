fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

### setup_ha_ci

```sh
[bundle exec] fastlane setup_ha_ci
```

Setup Continous Integration

### lint

```sh
[bundle exec] fastlane lint
```



### autocorrect

```sh
[bundle exec] fastlane autocorrect
```



### install_git_hooks

```sh
[bundle exec] fastlane install_git_hooks
```

Install the git pre-commit hook that runs autocorrect before each commit

### download_provisioning_profiles

```sh
[bundle exec] fastlane download_provisioning_profiles
```



### import_provisioning_profiles

```sh
[bundle exec] fastlane import_provisioning_profiles
```



### icons

```sh
[bundle exec] fastlane icons
```

Generate proper icons for all build trains

### update_swiftgen_config

```sh
[bundle exec] fastlane update_swiftgen_config
```

Update switftgen input/output files

### update_strings

```sh
[bundle exec] fastlane update_strings
```

Download latest localization files from Lokalize

### push_strings

```sh
[bundle exec] fastlane push_strings
```

Upload localized strings to Lokalise

### delete_lokalise_keys

```sh
[bundle exec] fastlane delete_lokalise_keys
```

Delete keys completely from the iOS app Lokalise project

### add_ios_platform_to_frontend_keys

```sh
[bundle exec] fastlane add_ios_platform_to_frontend_keys
```

Add the iOS platform to keys of the frontend Lokalise project, so update_strings downloads them

### delete_local_strings

```sh
[bundle exec] fastlane delete_local_strings
```

Remove keys from all Localizable.strings files and regenerate SwiftGen output

### unused_strings

```sh
[bundle exec] fastlane unused_strings
```

Find unused localized strings

### update_lokalise_metadata

```sh
[bundle exec] fastlane update_lokalise_metadata
```

Upload App Store Connect metadata to Lokalise

### update_asc_metadata

```sh
[bundle exec] fastlane update_asc_metadata
```

Download App Store Connect metadata from Lokalise and upload to App Store Connect Connect

### set_version

```sh
[bundle exec] fastlane set_version
```

Set version number

### update_notification_test_cases

```sh
[bundle exec] fastlane update_notification_test_cases
```

Update the test cases from the fcm repo

### update_dsyms

```sh
[bundle exec] fastlane update_dsyms
```



### test

```sh
[bundle exec] fastlane test
```

Run the iOS unit tests

### test_dashboards

```sh
[bundle exec] fastlane test_dashboards
```

Run the tests of what draws the dashboards on iOS (Sources/HADashboardRenderers)

### test_watch

```sh
[bundle exec] fastlane test_watch
```

Run the watchOS tests

### test_tvos

```sh
[bundle exec] fastlane test_tvos
```

Run the tvOS tests, and those of the package an Apple TV is signed in with

### e2e

```sh
[bundle exec] fastlane e2e
```

Run an end-to-end test against a running Home Assistant

### local_distribution

```sh
[bundle exec] fastlane local_distribution
```

Distribute from this Mac, asking for what the Distribute workflow reads from GitHub secrets

----


## iOS

### ios build

```sh
[bundle exec] fastlane ios build
```



### ios size

```sh
[bundle exec] fastlane ios size
```



----


## Mac

### mac build

```sh
[bundle exec] fastlane mac build
```



### mac build_native

```sh
[bundle exec] fastlane mac build_native
```

Build the native Mac app to download and try. It is not uploaded to App Store Connect.

----


## tvos

### tvos build

```sh
[bundle exec] fastlane tvos build
```



----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
