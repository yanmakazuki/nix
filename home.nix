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
  yaziChooserFile = "/tmp/helix-yazi-$PPID";
  yaziPickerScript = pkgs.writeShellScript "helix-yazi-picker" ''
    trap 'printf "\033[?1049h\033[?2004h" > /dev/tty' EXIT
    : > "$2"
    ${pkgs.yazi}/bin/yazi "$1" --chooser-file="$2"
  '';
  yaziPicker = [
    '':insert-output ${yaziPickerScript} "%{buffer_name}" "${yaziChooserFile}"''
    '':vsplit "%sh{head -n 1 ${yaziChooserFile}}"''
    ":redraw"
    ":set mouse false"
    ":set mouse true"
  ];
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

  programs.helix = {
    enable = true;
    settings = {
      theme = "tokyonight";
      editor = {
        line-number = "relative";
        clipboard-provider = "pasteboard";
      };
      keys.normal = {
        y = [
          "yank"
          "yank_to_clipboard"
        ];
        space = {
          e = yaziPicker;
          E = yaziPicker;
        };
      };
      keys.select.y = [
        "yank"
        "yank_to_clipboard"
      ];
    };
  };
}
