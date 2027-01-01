# Testing and debugging lanes

require 'json'
require 'shellwords'
require 'tempfile'

# Every available simulator of a platform, as `[runtime, device]` pairs.
def available_simulators(platform)
  JSON.parse(`xcrun simctl list devices available --json`)['devices']
      .select { |runtime, _| runtime.include?(platform) }
      .flat_map { |runtime, devices| devices.map { |device| [runtime, device] } }
end

# Newest available simulator of a given model, resolved to a UDID.
#
# A `name,OS=latest` destination is ambiguous whenever a device matches more than once (see the
# watch destination below), and the E2E lane needs the UDID anyway to erase the device first.
def newest_simulator(model, platform)
  newest = available_simulators(platform)
           .select { |_, device| device['name'] == model }
           .max_by { |runtime, _| runtime.scan(/\d+/).map(&:to_i) }
  UI.user_error!("No available #{platform} simulator named '#{model}'") if newest.nil?
  newest.last['udid']
end

# A freshly erased simulator answers no request for notification settings until SpringBoard has
# loaded its notification sources, part of the work it defers after booting: minutes on the runner,
# and longer while a test keeps the simulator busy. The app asks once, shortly after the frontend
# loads, and only then shows its permission request, so a flow that starts first never sees it.
# `simctl push` waits for the same answer before it delivers, so a notification sent to Settings
# returns once the simulator is ready.
def wait_for_notification_server(udid)
  payload = Tempfile.new(['e2e-ready', '.apns'])
  payload.write('{"aps":{"alert":"Simulator ready for the E2E flow"}}')
  payload.close
  started = Time.now
  sh("xcrun simctl push #{udid} com.apple.Preferences #{Shellwords.escape(payload.path)}")
  UI.message("Notification server answered after #{(Time.now - started).round}s")
ensure
  payload&.unlink
end

# Mounts a platform's simulator runtime again when CoreSimulator has lost it, see the script.
def ensure_simulator_runtime(platform)
  sh('../Tools/EnsureSimulatorRuntime.sh', platform)
end

# Runs a platform's tests, and once more with the runtime checked again when they fail. The
# disk-image daemon can also take the runtime down during the run, after the check before it
# ("The tvOS 27.2 simulator runtime is not available"), or leave a fresh simulator unable to connect
# ("The test runner hung before establishing connection"). One more attempt covers both; a genuine
# failure costs one extra run.
def with_simulator_runtime_retry(platform)
  yield
rescue StandardError => e
  UI.important("The #{platform} tests failed (#{e.message}), checking the runtime and trying once more")
  ensure_simulator_runtime(platform)
  yield
end

desc 'Update the test cases from the fcm repo'
lane :update_notification_test_cases do
  bundle_directory = File.expand_path('../Tests/Shared/notification_test_cases.bundle')
  zip_file = Tempfile.new(['archive', '.zip'])

  FileUtils.rm_rf bundle_directory
  FileUtils.mkdir_p bundle_directory

  begin
    archive_url = 'https://github.com/home-assistant/mobile-apps-fcm-push/archive/refs/heads/master.zip'
    unzip_path = 'mobile-apps-fcm-push-master/functions/test/fixtures/legacy/*.json'

    sh("curl -L #{archive_url} -o #{zip_file.path}")
    sh("unzip -j #{zip_file.path} -d #{bundle_directory} '#{unzip_path}'")
  ensure
    zip_file.unlink
  end
end

lane :update_dsyms do
  directory = File.expand_path('dSYMs')
  FileUtils.mkdir_p directory

  download_dsyms(
    after_uploaded_date: Date.today.prev_day(7).iso8601,
    app_identifier: 'io.robbie.HomeAssistant',
    output_directory: directory
  )

  FileUtils.rm_r directory
end

# A test that stops making progress used to burn the whole job and the cancelled run named nothing.
# The per-test allowance fails it instead, with a spindump of where it sat, and lets the rest of
# the run finish; the slowest snapshot suites take about a minute and a half.
def test_timeout_xcargs
  '-test-timeouts-enabled YES -default-test-execution-time-allowance 600'
end

# CI builds on Apple silicon only, so the x86_64 simulator slice is dead weight; the embedded watch
# app and its packages would otherwise be built for both, as `ONLY_ACTIVE_ARCH` only narrows the
# platform the destination names. The App target's SwiftLint phase is skipped as well: the CI lint
# job runs the same SwiftLint over the whole repository already.
def ci_build_xcargs
  "COMPILER_INDEX_STORE_ENABLE=NO ARCHS=arm64 DISABLE_SWIFTLINT=1 #{test_timeout_xcargs}"
end

# Each picture that does not match its reference goes to the test output, which CI uploads, instead of the
# simulator, which is gone with the runner. The snapshot tests read the folder from `SNAPSHOT_ARTIFACTS`:
# `xcodebuild` hands TEST_RUNNER_-prefixed variables to the test process with the prefix removed.
def keep_mismatched_pictures
  ENV['TEST_RUNNER_SNAPSHOT_ARTIFACTS'] = File.expand_path('../test_output/mismatched-pictures', __dir__)
end

# A failed test is run again before it counts: the shared runner is loaded enough that a wait
# generous on a Mac still lands late. A deterministic failure fails every attempt the same way.
#
# Only a test's last attempt is read from the results: fastlane counts each failed one otherwise, and
# the job fails although the test passed in the end and xcodebuild itself succeeded.
def retried_tests(retries)
  { number_of_retries: retries, output_remove_retry_attempts: true }
end

# A simulator of `model` on exactly iOS `version`, resolved to a UDID, created when the runtime is
# installed but has no such device. Runner images do not ship every model on every runtime: the
# xcode-27 image has iPhone 17 on iOS 27.0 but its 27.1 runtime only holds the iPhone Duo.
def pinned_ios_simulator(model, version)
  runtime_id = "com.apple.CoreSimulator.SimRuntime.iOS-#{version.tr('.', '-')}"
  existing = available_simulators('iOS').find do |runtime, device|
    runtime == runtime_id && device['name'] == model
  end
  return existing.last['udid'] if existing

  UI.user_error!("The iOS #{version} simulator runtime is not installed") unless runtime_installed?(runtime_id)
  device_type = "com.apple.CoreSimulator.SimDeviceType.#{model.tr(' ', '-')}"
  sh("xcrun simctl create #{Shellwords.escape(model)} #{device_type} #{runtime_id}").strip
end

def runtime_installed?(runtime_id)
  JSON.parse(`xcrun simctl list runtimes available --json`)['runtimes']
      .any? { |runtime| runtime['identifier'] == runtime_id }
end

desc 'Run the iOS unit tests'
lane :test do
  # The snapshot references were recorded on this iOS, and another runtime renders text and controls
  # differently enough to fail them, so the OS is pinned rather than `latest`: a runner image that
  # gains a newer runtime would otherwise fail the tests on whichever runner has it. CI boots the
  # same device ahead of time (.github/workflows/ci.yml), so bump both together, and only with the
  # references re-recorded on the new runtime: run the tests there with
  # `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=failed` and commit the references that changed.
  #
  # The pin moved from 27.0 to 27.2 when the 20261216 runner image made 27.0 unusable: a simulator on
  # it kept all three of the runner's cores busy for as long as it was booted, and the job either
  # lost the runner or ran into its time limit.
  simulator = pinned_ios_simulator('iPhone 17', '27.2')
  keep_mismatched_pictures
  run_tests(
    project: 'HomeAssistant.xcodeproj',
    scheme: 'Tests-Unit',
    result_bundle: true,
    skip_package_dependencies_resolution: true,
    skip_detect_devices: true,
    # Run only the `test` action: `build test` compiles every SPM target twice
    # because the plain `build` action disables testability for packages.
    skip_build: true,
    xcargs: ci_build_xcargs,
    # The scheme lets Xcode spread XCTest classes over simulator clones, but on the runner a second
    # clone could fail to launch the host app and stall the job, and two hosted processes starved
    # each other's main thread. Swift Testing already runs suites concurrently inside the one host,
    # where most of the time is spent, so a single simulator is as fast and does not stall.
    parallel_testing: false,
    **retried_tests(2),
    destination: "platform=iOS Simulator,id=#{simulator}"
  )
end

desc 'Run the tests of what draws the dashboards on iOS (Sources/HADashboardRenderers)'
lane :test_dashboards do
  # Beside the unit tests rather than among them: hundreds of page snapshots, which would take that
  # job past its time limit. They need no host app. The references are of the same simulator, see there.
  simulator = pinned_ios_simulator('iPhone 17', '27.2')
  keep_mismatched_pictures
  run_tests(
    project: 'HomeAssistant.xcodeproj',
    scheme: 'Tests-Dashboards',
    result_bundle: true,
    skip_package_dependencies_resolution: true,
    skip_detect_devices: true,
    skip_build: true,
    xcargs: ci_build_xcargs,
    parallel_testing: false,
    **retried_tests(2),
    destination: "platform=iOS Simulator,id=#{simulator}"
  )
end

desc 'Run the watchOS tests'
lane :test_watch do
  # The complication snapshot tests render the shared views on watchOS, so they run under the WatchApp
  # scheme on a watch simulator — the iOS run can't reach them. A plain name,OS destination is
  # ambiguous here: CI pairs a watch to a phone, and a paired watch matches twice ("multiple devices
  # matched"). Which model gets paired varies per runner, so resolve the 46mm's UDID and target it by
  # id, which is unambiguous even when paired. The references are rendered from the view rather than
  # from the screen, so the model only has to be one the runner image ships — bump it when that image
  # drops the one named here, or the destination resolves to nothing and the run fails before it
  # builds. CI boots the same device ahead of time (Tools/BootSimulator.sh), so keep the two in step.
  # The disk-image daemon can unmount the watchOS runtime and leave it that way, which both empties
  # the device list below and fails the run with "runtime is not available" (see
  # Tools/EnsureSimulatorRuntime.sh). Put it back before resolving the destination.
  ensure_simulator_runtime('watchOS')

  watch_model = 'Apple Watch Series 12 (46mm)'
  newest_watch = available_simulators('watchOS')
                 .select { |_, device| device['name'] == watch_model }
                 .max_by { |runtime, _| runtime.scan(/\d+/).map(&:to_i) }
  watch_destination =
    if newest_watch
      "platform=watchOS Simulator,id=#{newest_watch.last['udid']}"
    else
      "platform=watchOS Simulator,name=#{watch_model},OS=latest"
    end

  with_simulator_runtime_retry('watchOS') do
    run_tests(
      project: 'HomeAssistant.xcodeproj',
      scheme: 'WatchApp',
      only_testing: ['HomeAssistant-WatchAppTests'],
      parallel_testing: false,
      result_bundle: false,
      skip_package_dependencies_resolution: true,
      skip_detect_devices: true,
      skip_build: true,
      xcargs: ci_build_xcargs,
      **retried_tests(1),
      destination: watch_destination
    )
  end
end

desc 'Run the tvOS tests, and those of the package an Apple TV is signed in with'
lane :test_tvos do
  sh('cd ../Sources/HADevicePairing && swift test')

  ensure_simulator_runtime('tvOS')
  # CI boots this model ahead of time (.github/workflows/ci.yml), so keep the two in step. Which Apple
  # TVs an image ships changes, and nothing in these tests depends on the model, so any other will do.
  tv_model = 'Apple TV 4K (4th generation)'
  newest_tv = available_simulators('tvOS').max_by do |runtime, device|
    [device['name'] == tv_model ? 1 : 0, runtime.scan(/\d+/).map(&:to_i)]
  end
  UI.user_error!('There is no Apple TV simulator') unless newest_tv
  with_simulator_runtime_retry('tvOS') do
    run_tests(
      project: 'HomeAssistant.xcodeproj',
      scheme: 'TVApp',
      parallel_testing: false,
      result_bundle: false,
      skip_package_dependencies_resolution: true,
      skip_detect_devices: true,
      skip_build: true,
      xcargs: ci_build_xcargs,
      **retried_tests(1),
      destination: "platform=tvOS Simulator,id=#{newest_tv.last['udid']}"
    )
  end
end

desc 'Run an end-to-end test against a running Home Assistant'
lane :e2e do |options|
  url = options[:url] || 'http://localhost:8123'
  # Each test onboards from the welcome screen, so only one runs per erased simulator.
  test = options[:test] || 'OnboardingE2ETests'
  username = options[:username] || 'citest'
  password = options[:password] || 'h7jk99&U'
  model = options[:device] || 'iPhone 17'
  # The directory `.github/e2e/mtls/generate-certs.sh` wrote, when `url` goes through the mTLS
  # proxy: its CA is trusted by the simulator and its `client.p12` is handed to the flow.
  mtls = options[:mtls_certificates] && File.expand_path(options[:mtls_certificates])
  p12_password = options[:client_certificate_password] || 'e2ep12pass'

  # Fail here rather than three minutes into a build if the instance is not usable: this walks the
  # same login exchange the app performs during onboarding.
  verify = File.expand_path('../../Tools/home_assistant_e2e_auth.py', __dir__)
  verify_tls = if mtls
                 "--ca-certificate #{Shellwords.escape("#{mtls}/ca.pem")} " \
                   "--client-certificate #{Shellwords.escape("#{mtls}/client.pem")} " \
                   "--client-key #{Shellwords.escape("#{mtls}/client.key")} "
               else
                 ''
               end
  sh("python3 #{Shellwords.escape(verify)} --url #{Shellwords.escape(url)} " \
     "--username #{Shellwords.escape(username)} --password #{Shellwords.escape(password)} " \
     "#{verify_tls}--timeout 300 --require-component mobile_app")

  # The test starts from the welcome screen, so the app must not already have a server. Erasing is
  # also what puts the location and notification prompts back, which the flow answers on its way
  # through. This is why the lane never retries a failure: a second run would start onboarded.
  udid = newest_simulator(model, 'iOS')
  sh("xcrun simctl shutdown #{udid} || true")
  sh("xcrun simctl erase #{udid}")

  # Erasing also drops the keychain, so the CA goes in afterwards. Trusting it here keeps the flow
  # on the same path as a server with a public certificate: no security exception to accept, only
  # the client certificate to import. The simulator is shut down again straight away: left booted
  # it competes with the build for the runner's few cores and makes it four times slower, while
  # the trust store survives the shutdown and `xcodebuild` boots the simulator again for the test.
  if mtls
    sh("xcrun simctl boot #{udid}")
    sh("xcrun simctl bootstatus #{udid} -b")
    sh("xcrun simctl keychain #{udid} add-root-cert #{Shellwords.escape("#{mtls}/ca.pem")}")
    sh("xcrun simctl shutdown #{udid}")
  end

  # `xcodebuild` forwards TEST_RUNNER_-prefixed variables into the test process with the prefix
  # stripped, which is how the flow learns where to point the app.
  ENV['TEST_RUNNER_E2E_HOME_ASSISTANT_URL'] = url
  ENV['TEST_RUNNER_E2E_HOME_ASSISTANT_USERNAME'] = username
  ENV['TEST_RUNNER_E2E_HOME_ASSISTANT_PASSWORD'] = password
  if mtls
    ENV['TEST_RUNNER_E2E_CLIENT_CERTIFICATE_FILE'] = "#{mtls}/client.p12"
    ENV['TEST_RUNNER_E2E_CLIENT_CERTIFICATE_PASSWORD'] = p12_password
  end

  # Unlike the unit test lanes, this one builds: a UI test bundle is run against a separate app,
  # and the bare `test` action cannot resolve `UITargetAppPath` for an app that was never built.
  tests = {
    project: 'HomeAssistant.xcodeproj',
    scheme: 'Tests-UI',
    # The scheme also holds `HomeAssistantUITests`, the fastlane screenshot flow, which expects
    # notification fixtures this lane does not set up.
    only_testing: ["Tests-UI/#{test}"],
    skip_package_dependencies_resolution: true,
    skip_detect_devices: true,
    xcargs: 'COMPILER_INDEX_STORE_ENABLE=NO',
    destination: "platform=iOS Simulator,id=#{udid}"
  }
  # The widgets flow is some twenty tests long, and its plan only keeps the recordings of the ones
  # that fail, where the default plan keeps every recording.
  tests[:testplan] = 'Tests-UI-Widgets' if test == 'WidgetsE2ETests'

  # Built with the simulator shut down, then booted and left idle until it serves notification
  # settings, so the flow starts on a simulator that can show the app's permission request.
  run_tests(**tests, build_for_testing: true)
  sh("xcrun simctl boot #{udid}")
  sh("xcrun simctl bootstatus #{udid} -b")
  wait_for_notification_server(udid)
  run_tests(**tests, test_without_building: true, result_bundle: true, output_directory: 'fastlane/test_output/e2e')
end
