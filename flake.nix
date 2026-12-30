{
  description = "Development environment of Ulido";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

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

      # the same version as the workflows and FVM
      flutterVersion = (builtins.fromJSON (builtins.readFile ./.fvmrc)).flutter;
      flutter = pkgs.lib.throwIf (
        pkgs.flutter.version != flutterVersion
      ) "Flutter is ${pkgs.flutter.version} here but ${flutterVersion} in .fvmrc, see CONTRIBUTING.md" pkgs.flutter;

      # only the emulator images of Android 36, otherwise the ones of all the versions would be downloaded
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
          "microxr-sysimage-license"
        ];
      };
      androidHome = "${android.androidsdk}/libexec/android-sdk";
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          flutter
          pkgs.jdk17
          android.androidsdk

          # for the scripts, the workflows and the tools, the launch tests also need Chrome and Docker (or Podman)
          pkgs.shellcheck
          pkgs.actionlint
          pkgs.curl
          pkgs.git
          pkgs.go
          pkgs.gh
          pkgs.squashfsTools
          pkgs.resvg
          pkgs.oxipng

          # to see the website, see its README
          pkgs.python3
        ];

        # without it, "dart run" would not find Flutter on Nix
        FLUTTER_ROOT = flutter;

        ANDROID_HOME = androidHome;
        ANDROID_SDK_ROOT = androidHome;
        JAVA_HOME = pkgs.jdk17.home;

        # instead of the aapt2 that Gradle would download, which can not run on NixOS
        GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidHome}/build-tools/${buildToolsVersion}/aapt2";
      };
    };
}
