{
  description = "Development environment of Ulido";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  # usage: nix develop
  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          android_sdk.accept_license = true;
        };
      };

      buildToolsVersion = "36.0.0";

      # only keep the emulator images of Android 36, they are downloaded for all the platforms otherwise
      androidRepo = pkgs.lib.importJSON "${nixpkgs}/pkgs/development/mobile/androidenv/repo.json";
      repo = androidRepo // {
        images = { inherit (androidRepo.images) "36"; };
      };

      # versions expected by Flutter, see FlutterExtension.kt in the Flutter SDK
      android = pkgs.androidenv.composeAndroidPackages {
        inherit repo;
        platformVersions = [
          "34" # plugins
          "35" # plugins
          "36"
        ];
        buildToolsVersions = [ buildToolsVersion ];
        includeNDK = true;
        ndkVersions = [ "28.2.13676358" ];
        includeEmulator = true;
        includeSystemImages = true;
        systemImageTypes = [ "google_apis_playstore" ];
        abiVersions = [ "x86_64" ];
        extraLicenses = [
          "android-sdk-preview-license"
          "android-googletv-license"
          "android-sdk-arm-dbt-license"
          "google-gdk-license"
          "android-googlexr-license"
          "mips-android-sysimage-license"
        ];
      };
      androidHome = "${android.androidsdk}/libexec/android-sdk";
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.flutter
          pkgs.jdk17
          android.androidsdk
        ];

        ANDROID_HOME = androidHome;
        ANDROID_SDK_ROOT = androidHome;
        JAVA_HOME = pkgs.jdk17.home;

        # the aapt2 downloaded by Gradle can not run on NixOS
        GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidHome}/build-tools/${buildToolsVersion}/aapt2";
      };
    };
}
