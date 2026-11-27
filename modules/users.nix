{ config, pkgs, ... }:
let
  username = config.var.username;
in
{
  programs.zsh.enable = true;
  users = {
    defaultUserShell = pkgs.zsh;

    users.${username} = {
      linger = true;
      isNormalUser = true;
      description = "${username} account";
      extraGroups = [
        "systemd-journal"
        "networkmanager"
        "wheel"
      ];
    };
  };
}
