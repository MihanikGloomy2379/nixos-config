{ config, pkgs, ... }:
{
	programs.fish = {
		enable = true;
		interactiveShellInit = ''starship init fish | source'';
		shellAliases = {
			ls = "eza -a --icons=auto";
			ping = "gping";
			top = "btop";
			cat = "bat";
			find = "fd";
			ssh = "kitten ssh";
			rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#mihanik";
			update = "sudo nix flake update --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos#mihanik && git -C /etc/nixos commit -am 'Update'";
		};
	};
}
