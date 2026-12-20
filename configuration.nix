{ config, lib, pkgs, ... }:
let
  primaryUser = config.system.primaryUser;
  androidComposition = pkgs.androidenv.composeAndroidPackages {
    platformVersions = [ "35" "36" ];
    buildToolsVersions = [ "35.0.1" "36.0.0" ];
    includeNDK = true;
  };
  androidSdk = androidComposition.androidsdk;
  androidHome = "${androidSdk}/libexec/android-sdk";
in
{
  imports = [ ./macos.nix ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config = {
    android_sdk.accept_license = true;
    allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) [ "google-chrome" "vscode" ]
      || builtins.elem lib.teams.android (pkg.meta.teams or [ ]);
  };

  system.primaryUser = "yanmakazuki";
  system.stateVersion = 7;

  nix.package = pkgs.lix;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.variables = {
    EDITOR = "code --wait";
    VISUAL = "code --wait";
    ANDROID_HOME = androidHome;
    ANDROID_NDK_ROOT = "${androidHome}/ndk/${androidComposition.ndk-bundle.version}";
    NDK_HOME = "${androidHome}/ndk/${androidComposition.ndk-bundle.version}";
    JAVA_HOME = "${pkgs.jdk21.home}";
  };

  environment.systemPackages = with pkgs; [
    ghostty-bin
    google-chrome
    vscode
  ];

  users.users.${primaryUser}.home = "/Users/${primaryUser}";
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    extraSpecialArgs = { inherit androidSdk; };
    users.${primaryUser} = import ./home.nix;
  };
}
