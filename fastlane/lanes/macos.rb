# macOS platform specific lanes

# The "Mac App Store" profiles are for Mac Catalyst and a native app is refused with them, so it has its own.
# The launcher never was a Catalyst app.
def mac_app_store_profile(developer_id_profile)
  store = developer_id_profile.end_with?('Launcher') ? 'Mac App Store' : 'Mac App Store Native'
  developer_id_profile.sub('Mac Dev ID', store)
end

platform :mac do
  # Notarizes the app and zips it with the ticket stapled, so that it opens on any Mac.
  private_lane :notarize_and_zip do |options|
    attempts = 0

    begin
      notarize(package: options[:app])
    rescue StandardError => e
      puts "Failed with #{e}; retrying notarize in a few seconds..."

      sleep 5

      # retry a few times, then give up
      attempts += 1

      retry if attempts <= 3
      raise e
    end

    sh(
      'ditto',
      '-c',
      '-k',
      '--sequesterRsrc',
      '--keepParent',
      File.expand_path(options[:app]),
      options[:zip]
    )
  end

  desc 'Build the Mac app, signed for the App Store and with Developer ID. `upload:false` only has Apple validate it.'
  lane :build do |options|
    setup_ha_ci if is_ci

    specifiers = provisioning_profile_specifiers(sdk: 'macosx')
    developer_id_app_path = build_mac_app(
      # The project also still builds for Mac Catalyst, which is not released any more.
      destination: 'generic/platform=macOS',
      export_method: 'developer-id',
      skip_package_dependencies_resolution: true,
      skip_profile_detection: true,
      skip_package_pkg: true,
      disable_xcpretty: true,
      output_directory: './build/macos',
      export_options: {
        signingStyle: 'manual',
        provisioningProfiles: specifiers
      }
    )
    app_store_pkg_path = build_mac_app(
      archive_path: lane_context[SharedValues::XCODEBUILD_ARCHIVE],
      export_method: 'app-store',
      skip_package_dependencies_resolution: true,
      skip_profile_detection: true,
      skip_build_archive: true,
      skip_package_pkg: false,
      output_directory: './build/macos',
      export_options: {
        signingStyle: 'manual',
        provisioningProfiles: specifiers.transform_values { |v| mac_app_store_profile(v) }
      }
    )

    notarize_and_zip(app: developer_id_app_path, zip: '../build/macos/home-assistant-mac.zip')
    upload_binary_to_apple(
      type: 'osx',
      path: app_store_pkg_path,
      validate_only: options[:upload] == false
    )
  end
end
