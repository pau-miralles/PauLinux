{ config, pkgs, ... }:
{
  xdg.configFile = {
    "tmuxp".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.nixos-config/config/tmuxp";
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
        { name = "Downloads", text = "", fg = "reset" },
        { name = "notes",     text = "", fg = "magenta" },
        { name = "Pau",       text = "󰏿", fg = "red" },
        { name = "progra",    text = "", fg = "green" },
        { name = "Wires",     text = "󱑽", fg = "yellow" },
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
      historyLimit = 10000;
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
      fetch = "$HOME/.nixos-config/config/scripts/fetch.sh";
      sync = ''
        cd ~/.nixos-config/ &&
        nix flake update &&
        sudo nixos-rebuild switch --flake .#framework &&
        sudo nix-collect-garbage &&
        fwupdmgr refresh; fwupdmgr update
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
}
