{ ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    includes = [ "/etc/nixos/home-manager/config.local" ];

    settings = {
      "*" = {
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
        Compression = "yes";
        IdentitiesOnly = "yes";
        IdentityFile = [ "~/.ssh/other_key" ];
      };
      "github.com" = {
        User = "git";
        IdentityFile = "~/.ssh/github";
        IdentitiesOnly = true;
      };
    };
  };
}
