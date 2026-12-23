# tvOS platform specific lanes

platform :tvos do
  private_lane :create_archive do
    setup_ha_ci if is_ci
    specifiers = provisioning_profile_specifiers(sdk: 'appletvos')
    build_ios_app(
      scheme: 'TVApp',
      configuration: 'Release',
      destination: 'generic/platform=tvOS',
      export_method: 'app-store',
      skip_package_dependencies_resolution: true,
      skip_profile_detection: true,
      disable_xcpretty: true,
      output_directory: './build/tvos',
      output_name: 'Home Assistant TV',
      export_options: {
        signingStyle: 'manual',
        provisioningProfiles: specifiers
      }
    )
  end

  lane :build do
    ipa_path = create_archive
    upload_binary_to_apple(
      type: 'appletvos',
      path: ipa_path
    )
  end
end
