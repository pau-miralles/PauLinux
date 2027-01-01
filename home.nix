{ config, pkgs, lib, inputs, ... }:
let
  rofi-power = pkgs.writeShellScriptBin "rofi-power"
    (builtins.readFile ./config/scripts/rofi-power.sh);
  rofi-wlsunset = pkgs.writeShellScriptBin "rofi-wlsunset"
    (builtins.readFile ./config/scripts/rofi-wlsunset.sh);
  toggle-theme = pkgs.writeShellScriptBin "toggle-theme"
    (builtins.readFile ./config/scripts/toggle-theme.sh);
  low-battery-warning = pkgs.writeShellScriptBin "low-battery-warning"
    (builtins.readFile ./config/scripts/low-battery-warning.sh);
  colors = config.lib.stylix.colors.withHashtag;
in
{
  imports = [
    ./terminal.nix
    ./desktop.nix
    ./waybar.nix
  ];
  home.username = "pau";
  home.homeDirectory = "/home/pau";
  home.stateVersion = "26.05"; # Keep this the same as your system version
  home.sessionVariables = {
    GTK_IM_MODULE = "simple";
    _JAVA_AWT_WM_NONREPARENTING = "1";
  };
  home.packages = with pkgs; [
    obsidian
    libreoffice
    libgsf # ODF (LibreOffice) thumbnails
    gimp
    audacity
    mixxx
    netbeans
    inputs.dvr-patched.packages.${pkgs.stdenv.hostPlatform.system}.default
    distrobox # For Wires
    openmeters

    framework-tool-tui
    yazi
    tmuxp
    python3
    ffmpeg
    eza
    bat
    tealdeer
    cava
    bottom
    speedtest-cli

    wlsunset
    playerctl # Play/Pause buttons
    pavucontrol # GUI Audio Panel
    inputs.wlctl.packages.${pkgs.stdenv.hostPlatform.system}.default # TUI Network Manager
    bluetui # TUI Bluetooth Panel
    ffmpegthumbnailer # Video thumbnails
    jq
    zip
    unzip
    texpresso
    texliveFull
    gcc
    jdk
    jdt-language-server
    pyright
    nixd
    clang-tools # C/C++ (includes clangd)
    vscode-langservers-extracted # HTML/CSS/JSON/ESLint
    typescript-language-server
    arduino-language-server
    texlab

    toggle-theme
    rofi-power
    rofi-wlsunset
    low-battery-warning
  ];
  services.mako.enable = true; # Notification daemon
  services.syncthing.enable = true;
  systemd.user.services.syncthing.Install.WantedBy = lib.mkForce [ ];
  services.cliphist = {
    enable = true;
    allowImages = true;
  };

  xdg.configFile = {
    "mango".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.nixos-config/config/mango";
    "base00".text = colors.base00;
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "pau-miralles";
      email = "pm.miralles@pm.me";
    };
  };
}
