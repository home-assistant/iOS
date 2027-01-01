# macOS platform specific lanes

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

  lane :build do
    setup_ha_ci if is_ci

    specifiers = provisioning_profile_specifiers(sdk: 'macosx')
    developer_id_app_path = build_mac_app(
      # The project also builds natively for macOS; the release is still the Catalyst app and its profiles.
      destination: 'generic/platform=macOS,variant=Mac Catalyst',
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
        provisioningProfiles: specifiers.transform_values { |v| v.sub('Mac Dev ID', 'Mac App Store') }
      }
    )

    notarize_and_zip(app: developer_id_app_path, zip: '../build/macos/home-assistant-mac.zip')
    upload_binary_to_apple(
      type: 'osx',
      path: app_store_pkg_path
    )
  end

  desc 'Build the native Mac app to download and try. It is not uploaded to App Store Connect.'
  lane :build_native do
    setup_ha_ci if is_ci

    app_path = build_mac_app(
      destination: 'generic/platform=macOS',
      export_method: 'developer-id',
      skip_package_dependencies_resolution: true,
      skip_profile_detection: true,
      skip_package_pkg: true,
      disable_xcpretty: true,
      output_directory: './build/macos-native',
      export_options: {
        signingStyle: 'manual',
        provisioningProfiles: provisioning_profile_specifiers(sdk: 'macosx')
      }
    )
    notarize_and_zip(app: app_path, zip: '../build/macos-native/home-assistant-mac-native.zip')
  end
end
