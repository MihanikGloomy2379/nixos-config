{ config, pkgs, unstable, inputs, ... }:
{ 
  nixpkgs.config = {
    allowUnfree = true;
  };

  environment.systemPackages = with pkgs; [
    upower                          # Мониторинг питания
    radeontop                       # Мониторинг AMD GPU
    btop                            # Красивый монитор процессов
    sysstat                         # Системная статистика (mpstat и др.)
    coreutils                       # Базовые утилиты GNU (df, free и т.д.)
    networkmanager                  # Управление сетью
    bluez                           # Стек Bluetooth (убран дубликат)
    brightnessctl                   # Управление подсветкой
    udisks2                         # Демон для монтирования дисков
    udiskie                         # Автомонтирование флешек для трея
    libmtp                          # Поддержка протокола MTP (смартфоны)
    jmtpfs                          # Монтирование MTP в файловую систему
    gvfs                            # Виртуальная файловая система (нужна для Thunar)
    keyd                            # Демон для переназначения клавиш
    evtest                          # Тестирование устройств ввода
    libinput                        # Драйвер/утилиты устройств ввода
    android-tools                   # adb и fastboot
	ryzenadj                        # управление вольтажем температурами и мощностью проца
	stress-ng						# нагрузка для теста стабильности
	lm_sensors						# температуры из терминала
    # =========================================================================
    # Окружение Wayland, Hyprland и WM-утилиты
    # =========================================================================
    wayland
    xwayland                        # Слой совместимости для X11 приложений
    xwayland-satellite
    greetd                          # Экран входа в систему
    wl-clipboard                    # Работа с буфером обмена
    polkit_gnome
    grimblast                       # Скриншоты для Hyprland
#    wf-recorder                     # Запись экрана
    python313Packages.pywayland    # Зависимость для Wayland-скриптов

    # =========================================================================
    # Темы
    # =========================================================================
    adw-gtk3
    libsForQt5.qt5ct
    qt6Packages.qt6ct
	kdePackages.breeze

    # =========================================================================
    # Мультимедиа и Звук
    # =========================================================================
    pipewire                        # Звуковой сервер
    wireplumber                     # Менеджер сессий PipeWire (замена pactl -> wpctl)
    playerctl                       # Управление медиаплеерами из консоли
    vlc                             # Медиаплеер
    cava                            # Визуализатор звука в терминале
    aria2							# Загрузчик

    # =========================================================================
    # Терминальные CLI-утилиты и Скриптинг
    # =========================================================================
    micro                           # Простой текстовый редактор
    neovim                          # Продвинутый текстовый редактор
    fish                            # Интерактивная командная оболочка
    fastfetch                       # Системный инфо-скрипт (neofetch++ )
    curl
    wget
    bat                             # Продвинутый cat с подсветкой
    eza                             # Продвинутый ls с иконками
    fd                              # Быстрый поиск (замена find)
    fzf                             # Размытый поиск в консоли
    yazi                            # Быстрый консольный файловый менеджер
    ncdu                            # Анализатор занятого места
    gping                           # Графический пинг в терминале
    socat                           # Утилита направления потоков данных
    jq                              # Парсер JSON (необходим для скриптов Waybar/Eww)
    gawk                            # Обработка текста
    perl                            # Язык скриптов
    libpst							# Утилита для чтения Outlook бекапов
    tree							# Утилита для вывода дерева каталогов
#    imagemagick						# Обработка фото
	qrencode						# Утилита для генерации qr
	pkgs.openclaw-gateway

    # =========================================================================
    # Разработка (Rust, C/C++, Python)
    # =========================================================================
    git
    gh
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
    gcc
    pkg-config
    openssl.dev
    cmake
    python3
    openjdk25

    # =========================================================================
    # Архиваторы (Убраны все дубликаты)
    # =========================================================================
    zip
    unzip
    p7zip
    unrar
    file-roller                     # Графический архиватор

    # =========================================================================
    # Графические приложения (GUI)
    # =========================================================================
    unstable.kitty
	unstable.obsidian
	nautilus
    libreoffice-fresh               # Офисный пакет
    unstable.qbittorrent            # Торрент-клиент
    syncthing                       # Синхронизация файлов
	localsend
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.helium.packages.${system}.default	
    unstable.ladybird
    ckan							# KSP mod manager
	heroic
	signal-desktop
	whatsapp-electron
	
    # =========================================================================
    # ИИ, Виртуализация и Сетевой софт
    # =========================================================================
    bridge-utils                    # Сетевые мосты для виртуалок  
    steam-run                       # Запуск сторонних бинарников в окружении Steam
    gamescope
    glfw3-minecraft
    lutris
    winetricks
    protontricks
    #(pkgs.llama-cpp.override { vulkanSupport = true; })
    unstable.llama-cpp-vulkan
  ];

  # =========================================================================
  # Системные модули и настройки программ
  # =========================================================================
  programs.fish.enable = true;
  programs.fuse.userAllowOther = true;
  programs.dconf.enable = true;
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    libxi
    libxtst
    libxrender
    libxext
    libxcursor
    libxrandr
    libxxf86vm
    freetype
    fontconfig
    libGL
    glib
    zlib
    alsa-lib
  ];
  # ПРАВИЛЬНЫЙ ЗАПУСК STEAM В NixOS
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = false; # Открыть порты для Steam Remote Play
    dedicatedServer.openFirewall = false; 
    protontricks.enable = true;
  };

  # Настройка Flatpak
  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
      {
         name = "flathub-beta";
         location = "https://flathub.org/beta-repo/flathub-beta.flatpakrepo";
      }
    ];
    
    packages = [
      { appId = "ru.linux_gaming.PortProton"; origin = "flathub"; }
      { appId = "com.stremio.Stremio"; origin = "flathub"; }
      { appId = "org.telegram.desktop"; origin = "flathub"; }
    ];
    
    overrides = {
      "app.zen_browser.zen".context.filesystems = [ "home" ];
    };
  };

  # Шрифты
  fonts.packages = with pkgs; [
    jetbrains-mono
    noto-fonts
    noto-fonts-color-emoji
    twemoji-color-font
    font-awesome
    powerline-fonts
    powerline-symbols
    dosis
    cantarell-fonts
    noto-fonts-cjk-sans
    dejavu_fonts
    libertinus
    # В новых версиях Nixpkgs синтаксис для Nerd Fonts изменился:
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
  ];
  
  # Порталы и Hyprland
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
  };

  programs = {
  	niri.package = unstable.niri;
  	niri.enable = true;
  };
}
