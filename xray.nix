{ config, pkgs, ... }:
{
  systemd.services.xray = {
    enable = true;
    description = "Xray Service";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.xray}/bin/xray run -c /etc/xray/config.json";
      Restart = "always";
    };
  };
}
