{ config, pkgs, ... }:
let
  colors = config.lib.stylix.colors.withHashtag;
in
{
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
}
