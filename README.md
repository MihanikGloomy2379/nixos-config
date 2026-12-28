# NixOS configuration

Flake-based NixOS setup for my laptop, managed with Home Manager.

## Stack

- NixOS 26.05, Home Manager
- Niri (Wayland compositor) with Noctalia shell
- greetd + ReGreet
- fish, Starship, kitty

## Layout

| Path | Purpose |
|---|---|
| `flake.nix` | Inputs and host definition |
| `configuration.nix` | System settings and services |
| `packages.nix` | Packages and programs |
| `xray.nix` | Xray systemd service |
| `regreet.nix` | Login screen |
| `home-manager/` | User configuration, `*.nix` files are imported automatically |
| `home-manager/niri/` | Niri config split into KDL fragments, joined at build time |

## Not in the repository

These files are created manually:

- `/etc/xray/config.json`: Xray client config
- `/etc/aria2-rpc-secret`: aria2 RPC secret
- `home-manager/config.local`: private SSH hosts

## Build

```bash
sudo nixos-rebuild switch --flake /etc/nixos#mihanik
```

`hardware-configuration.nix` is specific to my machine. Replace it with your own before building.
