{ config, lib, pkgs, ... }:
{
  # ── Nix ──────────────────────────────────────────────────────────
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;
  nix.settings = {
  	extra-substituters = [ "https://noctalia.cachix.org" ];
  	extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };
  security.pam.services.noctalia = {};
  security.polkit.enable = true;
  security.rtkit.enable = true;
  security.sudo = {
    enable = true;
    wheelNeedsPassword = false;   # sudo без пароля
  };
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 2d";
  };
  
  # ── Загрузчик и ядро ─────────────────────────────────────────────
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_zen;
    kernelModules = [ "kvm-amd" ];
    kernelParams = [
      "acpi_osi=Linux"
      "acpi_sleep=nonvs"
      "acpi_backlight=native"
      "amd_pstate=active"
      # "mem_sleep_default=deep"
      "ttm.pages_limit=6291456"
    ];
  };
  zramSwap.enable = true;

  # ── Виртуализация ────────────────────────────────────────────────
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  # ── Сеть ─────────────────────────────────────────────────────────
  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
  };
  networking.firewall.allowedTCPPorts = [ 22000 ];          # Syncthing
  networking.firewall.allowedUDPPorts = [ 22000 21027 ];    # Syncthing

  # ── Локаль ───────────────────────────────────────────────────────
  i18n.defaultLocale = "en_US.UTF-8";

  # ── Сервисы ──────────────────────────────────────────────────────
  services = {
    #blueman.enable = true;
    #teamviewer.enable = true;
    power-profiles-daemon.enable = true;   # оставляем включённым (вместо auto-cpufreq)

    # Экран входа с ВЫБОРОМ СЕССИИ (Niri).
    # tuigreet показывает список сессий + спрашивает логин/пароль.
    # Сессии берутся из всех зарегистрированных wayland-сессий.
    greetd.enable = true;   # сам greeter (regreet) настраивается через programs.regreet ниже
	aria2 = {
		enable = true;
		rpcSecretFile = "/etc/aria2-rpc-secret";
	};

    automatic-timezoned.enable = true;
    accounts-daemon.enable = true;
    geoclue2.enable = true;

    keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings.main.capslock = "leftshift";
      };
    };

    udisks2 = {
      enable = true;
      settings."udisks2.conf".defaults.filesystem_mount_options = [ "x-gvfs-show" ];
    };

    gvfs.enable = true;
    upower.enable = true;

    xserver.videoDrivers = [ "amdgpu" ];
    dbus.enable = true;

    pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
      alsa.support32Bit = lib.mkForce false;
      wireplumber.enable = true;

      # LC3 для Bluetooth-аудио — новый формат WirePlumber 0.5 (вместо старого Lua)
      wireplumber.extraConfig."51-bluez-codecs" = {
        "monitor.bluez.properties" = {
          "bluez5.codecs" = [ "ldac" "aac" "lc3" "sbc" ];
          "bluez5.enable-lc3" = true;
        };
      };
      
      
    };

    # Закрытие крышки. Ключи — имена из logind.conf (HandleLidSwitch...),
    # в исходнике были неверные имена и потому игнорировались.
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
      HandleLidSwitchDocked = "ignore";
      HoldoffTimeoutSec = "1s";
    };

    udev.packages = [ pkgs.libmtp ];

    syncthing = {
      enable = true;
      user = "mihanik";
      dataDir = "/home/mihanik/unifolder";
      configDir = "/home/mihanik/.config/syncthing";
      guiAddress = "127.0.0.1:8384";
    };
  };

  # Автомонтирование USB/MTP с треем.
  # запускай udiskie через exec в конфиге niri. Проверь: systemctl --user status udiskie
  systemd.user.services.udiskie = {
    description = "Automount MTP/USB devices";
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.udiskie}/bin/udiskie --automount --tray";
      Restart = "always";
    };
  };

  # ── Железо ───────────────────────────────────────────────────────
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
    settings = {
      General = {
        Experimental = true;
        FastConnectable = true;
      };
      Policy.AutoEnable = false;
    };
  };

  # ── Пользователь ─────────────────────────────────────────────────
  users.users.mihanik = {
    isNormalUser = true;
    #extraGroups = [ "wheel" "networkmanager" "kvm" "libvirtd" "docker" ];
    extraGroups = [ "wheel" "networkmanager" "kvm" "ocrepo" ];

    shell = pkgs.fish;
  };

  users.groups.ocrepo = { };
  
  users.users.openclaw = {
    isNormalUser = true;
    group = "ocrepo";          # единственная группа
    homeMode = "700";
    shell = pkgs.bashInteractive;
    packages = [ pkgs.nodejs_24 ];
  };

  # ── Окружение ────────────────────────────────────────────────────
  environment.sessionVariables = {
    EDITOR = "micro";
    VISUAL = "micro";
  };

  system.stateVersion = "25.05";
}
