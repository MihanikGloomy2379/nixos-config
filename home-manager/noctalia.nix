{ config, pkgs, ... }:


let
  # Скрипт: берёт текущие обои (noctalia msg wallpaper-get), считает среднюю
  # яркость через ImageMagick и выставляет тёмную/светлую тему через
  # noctalia msg theme-mode-set. theme-mode-set пишет в settings.toml, который
  # перекрывает config.toml, поэтому фактический режим следует за обоями
  # (даже если в config.toml mode = "auto").
  wallpaperAutoMode = pkgs.writeShellScript "noctalia-wallpaper-auto-mode" ''
    set -eu
    wp="$(noctalia msg wallpaper-get 2>/dev/null || true)"
    case "$wp" in
      ""|color:*) exit 0 ;;       # пусто или сплошной цвет — выходим
    esac
    [ -f "$wp" ] || exit 0
    mean="$(${pkgs.imagemagick}/bin/magick "$wp" -colorspace Gray -resize 1x1 -format "%[fx:mean]" info: 2>/dev/null || true)"
    [ -n "$mean" ] || exit 0
    # mean в диапазоне 0..1. Порог 0.5: тёмные обои → dark, светлые → light.
    if [ "$(${pkgs.gawk}/bin/awk "BEGIN { print ($mean < 0.5) ? 1 : 0 }")" = 1 ]; then
      noctalia msg theme-mode-set dark
    else
      noctalia msg theme-mode-set light
    fi
  '';
in
{
  home.file.".config/noctalia/templates/starship.toml".text = ''
    [templates.starship]
    input_path  = "${config.home.homeDirectory}/.config/starship/starship-base-conf.toml"
    output_path = "$XDG_CONFIG_HOME/starship.toml"
  '';

  programs.noctalia = {
    enable = true;

    systemd.enable = false;

    settings = {

      audio.enable_overdrive = true;

      idle = {
        behavior_order = [ "lock" "screen-off" "lock-and-suspend" ];
        behavior = {
          lock = {
            action = "lock";
            enabled = true;
            timeout = 600;
          };
          lock-and-suspend = {
            action = "lock_and_suspend";
            enabled = true;
            timeout = 900;
          };
          screen-off = {
            action = "screen_off";
            enabled = true;
            timeout = 660;
          };
        };
      };

      location.auto_locate = true;

      shell = {
        font_family = "FiraCode Nerd Font";
        screen_time_enabled = true;
        settings_show_advanced = true;
        niri_overview_type_to_launch_enabled = true;
        panel.transparency_mode = "glass";
        animation.speed = 0.55;
      };

      theme = {
        community_palette = "m3-content";
        mode = "dark";
        source = "wallpaper";
        wallpaper_scheme = "vibrant";
        templates.builtin_ids = [ "niri" "btop" "Kitty" "qt" "gtk3" "gtk4" "starship" ];
        templates.community_ids = [ "zen-browser" ];
      };

      wallpaper = {
        default.path = "/home/mihanik/wallpapers/walpaper1.png";
        directory = "${config.home.homeDirectory}/wallpapers";
      };

      backdrop = {
        enabled        = true;
        blur_intensity = 0.5;
        tint_intensity = 0.3;
      };

      bar.default = {
        background_opacity = 0.0;
        border = "primary";
        border_width = 0;
        capsule = true;
        capsule_padding = 1.0;
        capsule_radius = 20;
        center = [ "group:g7" ];
        end = [ "group:g4" "group:g5" "group:g6" "group:g8" ];
        font_weight = 400;
        layer = "top";
        margin_edge = 8;
        margin_ends = 8;
        padding = 4;
        panel_overlap = 0;
        scale = 0.8;
        shadow = false;
        start = [ "group:g2" "group:g1" "group:g3" ];
        thickness = 25;
        widget_spacing = 4;

        capsule_group = [
          {
            fill = "surface_container";
            id = "g1";
            members = [ "cpu" "temp" "ram" ];
            opacity = 0.5;
            padding = 6.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
          {
            fill = "surface_container";
            id = "g2";
            members = [ "clock" "date" ];
            opacity = 0.5;
            padding = 6.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
          {
            fill = "surface_container";
            id = "g3";
            members = [ "control-center" "workspaces" "media" ];
            opacity = 0.5;
            padding = 6.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
          {
            fill = "surface_container";
            id = "g4";
            members = [ "tray" "keyboard_layout" "clipboard" "bluetooth" ];
            opacity = 0.5;
            padding = 3.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
          {
            fill = "surface_container";
            id = "g5";
            members = [ "network_rx" "network_tx" "network" ];
            opacity = 0.5;
            padding = 3.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
          {
            fill = "surface_container";
            id = "g6";
            members = [ "volume" "input_volume" "notifications" ];
            opacity = 0.5;
            padding = 1.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
          {
            fill = "surface_container";
            id = "g7";
            members = [ "audio_visualizer" "active_window" ];
            opacity = 0.5;
            padding = 6.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
          {
            fill = "surface_container";
            id = "g8";
            members = [ "brightness" "battery" ];
            opacity = 0.5;
            padding = 3.0;
            radius = 20.0;
            border = "primary";
            border_width = 0.5;
          }
        ];
      };

      notification = {
        background_opacity = 0.5;
        layer = "overlay";
      };

      osd = {
        background_opacity = 0.0;
        scale = 0.75;
      };

      lockscreen = {
        blurred_desktop = true;
      };

      lockscreen_widgets = {
        enabled = true;
        schema_version = 1;
        widget_order = [ "lockscreen-login-box@eDP-1" ];

        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };

        widget = {
          "lockscreen-login-box@eDP-1" = {
            cx = 823.0;
            cy = 906.0;
            output = "eDP-1";
            rotation = 0.0;
            type = "login_box";
          };
        };
      };

      widget = {
        active_window = {
          max_length = 200;
        };
        audio_visualizer = {
          bands = 64;
          mirrored = false;
          width = 130.0;
        };
        battery = {
          capsule = true;
          capsule_opacity = 0.5;
          font_weight = 500;
          hide_when_full = true;
          scale = 0.9;
        };
        media = {
          hide_when_no_media = true;
          max_length = 260;
          min_length = 0;
        };
      };

      hooks = {
        started = "${wallpaperAutoMode}";
        wallpaper_changed = "${wallpaperAutoMode}";
      };

    };
  };
}
