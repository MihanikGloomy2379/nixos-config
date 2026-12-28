{ lib, ... }:

# ╔══════════════════════════════════════════════════════════════════╗
# ║  niri.nix — модульный конфиг niri через home-manager.              ║
# ║                                                                    ║
# ║  niri (в отличие от hyprland) НЕ умеет source/include внутри       ║
# ║  config.kdl. Поэтому «модульность» делаем на уровне Nix: каждый    ║
# ║  кусок лежит в отдельном файле home-manager/niri/*.kdl, а здесь    ║
# ║  они склеиваются в один ~/.config/niri/config.kdl при сборке.      ║
# ║                                                                    ║
# ║  Важно (флейки): новые файлы niri/*.kdl нужно ДОБАВИТЬ в git        ║
# ║  (`git add`), иначе сборка их не увидит.                            ║
# ║                                                                    ║
# ║  Сам niri включается на уровне системы (programs.niri.enable)      ║
# ║  в configuration.nix — этот файл только пишет конфиг.              ║
# ╚══════════════════════════════════════════════════════════════════╝

let
  # Порядок не критичен для niri, но логично читается сверху вниз.
  # ОДИНОЧНЫЕ секции (input, layout, binds, debug, blur, animations,
  # environment) должны встречаться РОВНО один раз во всех фрагментах.
  fragments = [
    "Env.kdl"                 # окружение, скриншоты, hotkey-overlay
    "Input.kdl"               # клавиатура, тачпад, мышь
    "Monitors.kdl"            # output / мониторы
    "LookAndFeel.kdl"         # layout, рамка-градиент, blur, анимации
    "WindowsAndWorkspace.kdl" # window-rule: скругление, прозрачность
    "Autostart.kdl"           # spawn-at-startup
    "Noctalia.kdl"            # интеграция Noctalia (правила окон/слоёв, debug)
    "Keybindings.kdl"         # binds (один блок на весь конфиг!)
  ];
in
{
  xdg.configFile."niri/config.kdl".text =
    lib.concatMapStringsSep "\n\n"
      (f: builtins.readFile (./niri + "/${f}"))
      fragments;
}
