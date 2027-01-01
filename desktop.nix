{ config, pkgs, inputs, ... }:
let
  inherit (config.lib.formats.rasi) mkLiteral;
  colors = config.lib.stylix.colors.withHashtag;
in
{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory"  = [ "thunar.desktop" ];
      "application/pdf"  = [ "org.pwmt.zathura.desktop" ];
      "image/jpeg"       = [ "mpv.desktop" ];
      "image/png"        = [ "mpv.desktop" ];
      "image/gif"        = [ "mpv.desktop" ];
      "image/webp"       = [ "mpv.desktop" ];
      "image/svg+xml"    = [ "firefox.desktop" ];
      "video/mp4"        = [ "mpv.desktop" ];
      "video/webm"       = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "audio/mpeg"       = [ "mpv.desktop" ];
      "audio/ogg"        = [ "mpv.desktop" ];
      "audio/flac"       = [ "mpv.desktop" ];
      "audio/x-wav"      = [ "mpv.desktop" ];
    };
  };

  programs.zathura = {
    enable = true;
    options = {
      selection-clipboard = "clipboard";
      recolor = true;
      recolor-keephue = true;
      search-hadjust = false;
    };
  };

  programs.mpv = {
    enable = true;
    scripts = with pkgs.mpvScripts; [
      autoload
      mpv-gallery-view
      thumbfast
      mpris
    ];
    config = {
      gpu-context = "wayland";
      hwdec = "auto-safe";
      vo = "gpu";
      prefetch-playlist-index = "yes";
      sws-scaler = "fast-bilinear";
      video-sync = "display-resample";
      image-display-duration = "inf";
      osd-bar = "no";
    };
    bindings = {
      "l" = "seek 5";
      "h" = "seek -5";
      "." = "add volume 2";
      "," = "add volume -2";
      "j" = "playlist-prev";
      "k" = "playlist-next";
      "f" = "cycle fullscreen";
      "q" = "quit";
      "g" = "script-binding playlist-view-toggle";
      "+" = "add video-zoom 0.1";
      "-" = "add video-zoom -0.1";
      "=" = "set video-zoom 0; set video-pan-x 0; set video-pan-y 0";
      "Ctrl+h" = "add video-pan-x 0.05";
      "Ctrl+l" = "add video-pan-x -0.05";
      "Ctrl+k" = "add video-pan-y 0.05";
      "Ctrl+j" = "add video-pan-y -0.05";
    };
  };

  programs.firefox = {
    configPath = ".mozilla/firefox";
    enable = true;
    profiles.default = {
      id = 0;
      name = "default";
      extensions.force = true;
      userChrome = ''
        ${builtins.readFile "${inputs.foxone}/userChrome.css"}
        ${builtins.readFile ./config/firefox/userChrome.css}
      '';
      userContent = ''
        ${builtins.readFile "${inputs.foxone}/userContent.css"}
        ${builtins.readFile ./config/firefox/userContent.css}
      '';
      extraConfig = ''
        ${builtins.readFile "${inputs.betterfox}/user.js"}
        user_pref("browser.display.background_color", "${colors.base00}");
        user_pref("browser.display.foreground_color", "${colors.base07}");
        user_pref("browser.anchor_color", "${colors.base05}");
        user_pref("browser.visited_color", "${colors.base05}");
        /* --- Stylesheet & Display --- */
        user_pref("ui.key.menuAccessKeyFocuses", false);
        user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
        user_pref("browser.tabs.drawInTitlebar", true);
        user_pref("browser.compactmode.show", true);
        user_pref("browser.uidensity", 1);
        user_pref("widget.wayland.fractional-scale.enabled", true);
        user_pref("full-screen-api.ignore-widgets", true);
        /* --- Performance, Input & Animations --- */
        user_pref("browser.startup.preXulSkeletonDocument", true);
        user_pref("ui.prefersReducedMotion", 1);
        user_pref("apz.overscroll.enabled", false);
        user_pref("browser.quitShortcut.disabled", true);
        user_pref("browser.gesture.swipe.left", "");
        user_pref("browser.gesture.swipe.right", "");
        user_pref("full-screen-api.transition-duration.enter", "0 0");
        user_pref("full-screen-api.transition-duration.leave", "0 0");
        user_pref("full-screen-api.warning.delay", 0);
        user_pref("full-screen-api.warning.timeout", 0);
      '';
      search = {
        force = true;
        default = "Brave";
        engines = {
          "Brave" = {
            urls = [{
              template = "https://search.brave.com/search";
              params = [
                { name = "q"; value = "{searchTerms}"; }
              ];
            }];
          };
        };
      };
    };
  };
  stylix.targets.firefox = {
    profileNames = [ "default" ];
    colorTheme.enable = true;
  };

  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    plugins = [ pkgs.rofi-calc pkgs.rofi-emoji ];
    settings = {
      modi = "drun,calc";
      show-icons = true;
      display-drun = " ";
      display-calc = " ";
      sidebar-mode = false;
      kb-mode-next = "Shift+Right";
      kb-mode-previous = "Shift+Left";
      dpi = 192;
      drun-display-format = "{name}";
      emoji-format = "{name}";
    };
    theme = {
      "listview" = {
        lines = 8;
        columns = 1;
        fixed-height = false;
      };
      "element" = {
        padding = mkLiteral "6px";
      };
      "element-icon" = {
        size = mkLiteral "0";
      };
      "element-text" = {
        vertical-align = mkLiteral "0.5";
      };
    };
  };
}
