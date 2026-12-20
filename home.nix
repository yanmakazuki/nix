{ pkgs, androidSdk, ... }:
let
  rustToolchain = pkgs.rust-bin.stable.latest.default.override {
    extensions = [
      "rust-src"
      "rust-analyzer"
    ];
    targets = [
      "aarch64-linux-android"
      "armv7-linux-androideabi"
      "x86_64-linux-android"
      "i686-linux-android"
    ];
  };
in
{
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    nodejs
    rustToolchain
    cargo-ndk
    cargo-apk
    androidSdk
    jdk21
    gradle
    pyright
    git
    gh
    lazygit
    opencode
    yazi
  ];

  xdg.configFile."ghostty/config".text = ''
    theme = TokyoNight Night
    background-opacity = 0.8
  '';
}
