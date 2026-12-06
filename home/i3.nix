{
  config,
  lib,
  pkgs,
  ...
}:
let
  mod = "Mod1";
  c = config.lib.stylix.colors.withHashtag;
  font = config.stylix.fonts.monospace.name;

  workspaces = lib.concatMapStrings (
    i:
    let
      ws = toString i;
      code = toString (i + 9);
    in
    ''
      bindcode ${mod}+${code} workspace number ${ws}
      bindcode ${mod}+Shift+${code} move container to workspace number ${ws}
    ''
  ) (lib.range 1 10);
in
{
  home.packages = with pkgs; [
    ghostty
    firefox
    maim
    xclip
    xdotool
    i3lock
    pavucontrol
    xdg-utils
  ];

  xsession = {
    enable = true;
    scriptPath = ".hm-xsession";

    windowManager.i3 = {
      enable = true;
      config = {
        modifier = mod;
        terminal = "ghostty";
        menu = "rofi -show drun";
        bars = [ ];

        gaps = {
          inner = 10;
          outer = 4;
        };
        window = {
          border = 2;
          titlebar = false;
        };
        floating = {
          border = 2;
          titlebar = false;
        };
        focus.followMouse = false;

        # Remplacés par les bindcode de extraConfig
        keybindings = lib.mkOptionDefault (
          lib.genAttrs (lib.concatMap (k: [
            "${mod}+${k}"
            "${mod}+Shift+${k}"
          ]) (map toString (lib.range 0 9))) (_: null)
          // {
            "${mod}+d" = "exec rofi -show drun";
            "${mod}+Tab" = "exec rofi -show window";
            "${mod}+h" = "focus left";
            "${mod}+j" = "focus down";
            "${mod}+k" = "focus up";
            "${mod}+l" = "focus right";
            "${mod}+Shift+h" = "move left";
            "${mod}+Shift+j" = "move down";
            "${mod}+Shift+k" = "move up";
            "${mod}+Shift+l" = "move right";
            "${mod}+b" = "split h";
            "${mod}+v" = "split v";
            "${mod}+Shift+x" = "exec i3lock -c ${lib.removePrefix "#" c.base00}";
            "${mod}+Shift+s" = "exec maim -s | xclip -selection clipboard -t image/png";
          }
        );
      };
      extraConfig = workspaces;
    };
  };

  # picom est déjà géré par picom.service
  xdg.configFile."autostart/picom.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  services.picom = {
    enable = true;
    backend = "xrender";
    fade = true;
    fadeDelta = 4;
    shadow = true;
    shadowOpacity = 0.4;
    settings = {
      corner-radius = 8;
      rounded-corners-exclude = [ "class_g = 'Polybar'" ];
    };
  };

  services.polybar = {
    enable = true;
    package = pkgs.polybar.override {
      i3Support = true;
      pulseSupport = true;
    };
    script = "polybar main &";
    settings = {
      "bar/main" = {
        width = "100%";
        height = 30;
        radius = 8;
        border-size = 8;
        border-bottom-size = 0;
        border-color = "#00000000";
        background = c.base00;
        foreground = c.base05;
        padding-left = 2;
        padding-right = 2;
        module-margin = 1;
        separator = "|";
        separator-foreground = c.base03;
        font-0 = "${font}:size=11;3";
        modules-left = "i3";
        modules-center = "xwindow";
        modules-right = "cpu memory pulseaudio date";
        wm-restack = "i3";
        enable-ipc = true;
      };

      "module/i3" = {
        type = "internal/i3";
        pin-workspaces = true;
        label-focused = "%index%";
        label-focused-background = c.base02;
        label-focused-foreground = c.base0A;
        label-focused-padding = 1;
        label-unfocused = "%index%";
        label-unfocused-padding = 1;
        label-visible = "%index%";
        label-visible-padding = 1;
        label-urgent = "%index%";
        label-urgent-background = c.base08;
        label-urgent-padding = 1;
      };

      "module/xwindow" = {
        type = "internal/xwindow";
        label = "%title:0:60:...%";
      };

      "module/cpu" = {
        type = "internal/cpu";
        interval = 2;
        format-prefix = " ";
        format-prefix-foreground = c.base0B;
        label = "%percentage:2%%";
      };

      "module/memory" = {
        type = "internal/memory";
        interval = 2;
        format-prefix = " ";
        format-prefix-foreground = c.base0D;
        label = "%percentage_used:2%%";
      };

      "module/pulseaudio" = {
        type = "internal/pulseaudio";
        format-volume-prefix = " ";
        format-volume-prefix-foreground = c.base0E;
        label-volume = "%percentage%%";
        label-muted = " muet";
        label-muted-foreground = c.base03;
        click-right = "pavucontrol";
      };

      "module/date" = {
        type = "internal/date";
        interval = 5;
        date = "%a %d %b";
        time = "%H:%M";
        format-prefix = " ";
        format-prefix-foreground = c.base0A;
        label = "%date%  %time%";
      };
    };
  };

  services.dunst.enable = true;

  programs.rofi = {
    enable = true;
    settings = {
      terminal = "ghostty";
      show-icons = true;
      display-drun = " ";
      display-window = " ";
      drun-display-format = "{name}";
    };
  };
}
