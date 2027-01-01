{ config, pkgs, lib, inputs, ... }:
let
  inherit (config.lib.formats.rasi) mkLiteral;
  rofi-power = pkgs.writeShellScriptBin "rofi-power"
    (builtins.readFile ./config/rofi-power.sh);
  rofi-wlsunset = pkgs.writeShellScriptBin "rofi-wlsunset"
    (builtins.readFile ./config/rofi-wlsunset.sh);
  toggle-theme = pkgs.writeShellScriptBin "toggle-theme"
    (builtins.readFile ./config/toggle-theme.sh);
  low-battery-warning = pkgs.writeShellScriptBin "low-battery-warning"
    (builtins.readFile ./config/low-battery-warning.sh);
  colors = config.lib.stylix.colors.withHashtag;
in
{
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
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "thunar.desktop" ];
      "application/pdf" = [ "org.pwmt.zathura.desktop" ];
      "image/jpeg" = [ "mpv.desktop" ];
      "image/png" = [ "mpv.desktop" ];
      "image/gif" = [ "mpv.desktop" ];
      "image/webp" = [ "mpv.desktop" ];
      "image/svg+xml" = [ "firefox.desktop" ];
      "video/mp4" = [ "mpv.desktop" ];
      "video/webm" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "audio/mpeg" = [ "mpv.desktop" ];
      "audio/ogg" = [ "mpv.desktop" ];
      "audio/flac" = [ "mpv.desktop" ];
      "audio/x-wav" = [ "mpv.desktop" ];
    };
  };

  xdg.configFile = {
    "tmuxp".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.nixos-config/config/tmuxp";
    "mango".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.nixos-config/config/mango";
    "base00".text = colors.base00;
    "yazi/theme.toml".text = ''
      [tabs]
      sep_inner = { open = "", close = "" }
      sep_outer = { open = "", close = "" }
      [indicator]
      padding = { open = "", close = "" }
      [status]
      sep_left  = { open = "", close = "" }
      sep_right = { open = "", close = "" }
      [icon]
      prepend_dirs = [
        { name = "Downloads",     text = "", fg = "reset" },
        { name = "notes",         text = "", fg = "magenta" },
        { name = "Pau",           text = "󰏿", fg = "red" },
        { name = "progra",        text = "", fg = "green" },
        { name = "Wires",         text = "󱑽", fg = "yellow" },
      ]
    '';
  };

  programs.foot = {
    enable = true;
    settings = {
      scrollback.lines = 1000;
      mouse.hide-when-typing = "yes";
    };
  };

  programs.tmux = {
    enable = true;
    shortcut = "a";
    mouse = true;
    escapeTime = 0;
    baseIndex = 1;
    keyMode = "vi";
    terminal = "tmux-256color";
    plugins = with pkgs.tmuxPlugins;[
      vim-tmux-navigator
      yank
      open
    ];
    extraConfig = ''
      set -ga terminal-features ",*:RGB"
      set -ga terminal-features '*:Ss=\E[%p1%d q:Se=\E[2 q'
      set -g set-clipboard on
      set -g focus-events on
      bind C-l send-keys 'C-l'
      bind - display-popup -E -w 75% -h 75% "tmux new-session -A -s scratchpad"
      bind -n M-f resize-pane -Z
      bind -n M-C-h previous-window
      bind -n M-C-l next-window

      # Status Bar (vim-tpipeline)
      set -g status-style "bg=default,fg=#${config.lib.stylix.colors.base0A}"
      set -g status-justify absolute-centre
      set -g status-left-length 99
      set -g status-right-length 99
      set -g status-left ""
      set -g status-right ""

      # Stylix styling
      set -g window-status-style "fg=#${config.lib.stylix.colors.base04}"
      set -g window-status-format "#W"
      set -g window-status-current-style "bg=default,fg=#${config.lib.stylix.colors.base09},bold"
      set -g window-status-current-format "#W"

      # Windows
      bind c new-window -c "#{pane_current_path}"
      set -g renumber-windows on
      set -g base-index 1
      set-window-option -g pane-base-index 1

      # Split Windows (Vim Style)
      unbind '"'
      unbind %
      bind v split-window -h -c "#{pane_current_path}"
      bind s split-window -v -c "#{pane_current_path}"

      # Panes
      bind -r H swap-pane -U
      bind -r L swap-pane -D
      bind -r Left  resize-pane -L 5
      bind -r Down  resize-pane -D 5
      bind -r Up    resize-pane -U 5
      bind -r Right resize-pane -R 5

      # Alt+number to select window
      bind -n M-1 select-window -t 1
      bind -n M-2 select-window -t 2
      bind -n M-3 select-window -t 3
      bind -n M-4 select-window -t 4
      bind -n M-5 select-window -t 5
      bind -n M-6 select-window -t 6

      # Vim-like Copy
      bind-key -T copy-mode-vi v send-keys -X begin-selection
      bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
      bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy"
      unbind -T copy-mode-vi MouseDragEnd1Pane
    '';
  };

  programs.neovim = {
    withRuby = false;
    withPython3 = false;
    enable = true;
    plugins = with pkgs.vimPlugins;[
      nvim-treesitter.withAllGrammars
    ];
    initLua = ''
      dofile("${config.home.homeDirectory}/.nixos-config/config/nvim/init.lua")
    '';
  };
  stylix.targets.neovim = {
    enable = true;
    colors.enable = true;
    plugin = "mini.base16";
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

  programs.bash = {
    enable = true;
    enableCompletion = true;
    shellAliases = {
      ls = "eza --icons --hyperlink auto";
      ll = "eza -l --header --icons --hyperlink auto";
      la = "eza -a --icons --hyperlink auto";
      lt = "eza -T --level=2 --icons --hyperlink auto";
      ltt = "eza -T --icons --hyperlink auto";
      v = "nvim";
      a = "tmux new -A -s a";
      fetch = "$HOME/.nixos-config/config/fetch.sh";
      sync = ''
        cd ~/.nixos-config/ &&
        nix flake update &&
        sudo nixos-rebuild switch --flake .#framework &&
        sudo nix-collect-garbage &&
        fwupdmgr refresh &&
        fwupdmgr update
      '';
      btm = ''
        btm -g --battery \
        --process_default_sort mem \
        --process_memory_as_value \
        --time_delta 30s \
        --memory_legend top-left \
        --short_gpu_names \
        --network_legend top-left \
        --disk_use_binary_prefix
      '';
      tf = "tmuxp freeze";
    };
    initExtra = ''
      export PS1="❭\w " # Custom Prompt
      PROMPT_COMMAND="''${PROMPT_COMMAND:+$PROMPT_COMMAND; }printf '\\033[5 q'" # cursor
      # Environment Variables
      export VISUAL='nvim'
      export EDITOR='nvim'
      # Tmux function:
      tm() {
          if [ -z "$1" ]; then
              tmux ls | bat --style=plain --language=TOML
              echo .
              eza -T $HOME/.nixos-config/config/tmuxp/ | tail -n +2
          else
              if tmuxp load "$1" --check 2>/dev/null ||
                  [ -f "$HOME/.nixos-config/config/tmuxp/$1.yaml" ]; then
                  tmuxp load "$1" -y
          else
              tmux new -A -s "$1"
              fi
          fi
      }
      # Tmuxp freeze:
      tmf() { tmuxp freeze "$1" -o ~/.config/tmuxp/"$1".yaml; }
      # Yazi Function (Shell Wrapper)
      function y() {
          local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
          yazi "$@" --cwd-file="$tmp"
          if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
              builtin cd -- "$cwd"
          fi
          rm -f -- "$tmp"
      }
    '';
  };
  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };
  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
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
        ${builtins.readFile ./config/firefox/FoxOne/userChrome.css}
        ${builtins.readFile ./config/firefox/userChrome.css}
      '';
      userContent = ''
        ${builtins.readFile ./config/firefox/FoxOne/userContent.css}
        ${builtins.readFile ./config/firefox/userContent.css}
      '';
      extraConfig = ''
        ${builtins.readFile ./config/firefox/betterfox.js}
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

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "bottom";
        height = 18;
        modules-left = [ "battery" "power-profiles-daemon" "temperature" "mango/window" ];
        modules-center = [ "mango/workspaces" ];
        modules-right = [ "network" "backlight" "pulseaudio" "clock" ];
        "mango/workspaces" = {
          format = "{icon}";
          hide-empty = true;
          on-click = "activate";
          format-icons = {
            "1" = "I";
            "2" = "II";
            "3" = "III";
            "4" = "IV";
            "5" = "V";
            "6" = "VI";
            "7" = "VII";
            "8" = "VIII";
            "9" = "IX";
          };
        };
        "mango/window" = {
          format = "{title}";
          max-length = 30;
        };
        "battery" = {
          interval = 60;
          format = "{capacity}% ({time})";
          format-charging = "{capacity}% ({time}) ";
          on-click = ''
            foot --title=bar --override=font=monospace:size=16 \
            btm -g --battery \
            --process_default_sort mem \
            --process_memory_as_value \
            --time_delta 30s \
            --memory_legend top-left \
            --short_gpu_names \
            --network_legend top-left \
            --disk_use_binary_prefix
            '';
        };
        "temperature" = {
          hwmon-path = "/sys/class/hwmon/hwmon6/temp1_input";
          critical-threshold = 90;
          format-critical = " {temperatureC}°C";
          format = "{temperatureC}°C";
        };
        "network" = {
          format-wifi = "{essid} ({signalStrength}%)";
          format-ethernet = "󰈀";
          tooltip-format = "{ifname} via {gwaddr}";
          format-linked = "{ifname} (No IP)";
          format-disconnected = "Disconnected";
          on-click = "foot --title=bar wlctl";
        };
        "backlight" = {
          format = "{percent}%";
        };
        "pulseaudio" = {
          format = "{volume}%";
          format-bluetooth = "{volume}% ";
          format-muted = "";
          scroll-step = 1;
          on-click = "${pkgs.pavucontrol}/bin/pavucontrol";
        };
        "power-profiles-daemon" = {
          format = "{icon}";
          tooltip-format = "{profile}";
          tooltip = true;
          format-icons = {
            performance = "";
            balanced = "";
            power-saver = "󰌪";
          };
        };
        "clock" = {
          interval = 1;
          format = "{:%d-%m-%y %H:%M:%S}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<span color='${colors.base0A}'><b>{}</b></span>";
              days = "<span color='${colors.base05}'><b>{}</b></span>";
              weeks = "<span color='${colors.base09}'><b>W{}</b></span>";
              weekdays = "<span color='${colors.base0D}'><b>{}</b></span>";
              today = "<span color='${colors.base08}'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            on-click-right = "mode";
            on-scroll-up = "shift_up";
            on-scroll-down = "shift_down";
          };
        };
      };
    };
    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: inherit;
        min-height: 0;
      }
      #workspaces button {
        padding: 0 3px;
      }
      #battery,
      #clock,
      #workspaces,
      #mode,
      #temperature,
      #network,
      #pulseaudio,
      #backlight,
      #power-profiles-daemon {
        padding: 0 8px;
      }
    '';
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "pau-miralles";
      email = "pm.miralles@pm.me";
    };
  };
}
