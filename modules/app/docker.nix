{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.modules.docker.enable = lib.mkEnableOption "Wether enable docker";
  config = lib.mkIf config.modules.docker.enable {
    environment.systemPackages = with pkgs; [ docker ];
    users.users."${config.var.username}".extraGroups = [ "docker" ];
    networking.firewall.trustedInterfaces = [ "docker0" ];
    virtualisation = {
      docker = {
        enable = true;
        autoPrune.enable = true;
      };
    };
  };
}
