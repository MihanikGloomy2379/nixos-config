{ config, lib, pkgs, ... }:
{
  programs.regreet = {
    enable = true;
    # GTK-тема и оформление
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    cursorTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    font = {
      name = "FiraCode Nerd Font";
      size = 14;
      package = pkgs.nerd-fonts.fira-code;
    };
    # Фоновое изображение (внутри settings → [background] в regreet.toml)
    settings.background = {
      path = "/home/mihanik/Pictures/walpaper1.png";  # ← замени на свой путь
      fit = "Cover";  # Cover / Contain / Fill / ScaleDown
    };
    # GTK CSS для дополнительной стилизации
    extraCss = ''
      window {
        border-radius: 0;
      }
      box.login-dialog {
        border-radius: 12px;
        background-color: alpha(@theme_bg_color, 0.85);
        padding: 32px;
      }
    '';
  };
}
