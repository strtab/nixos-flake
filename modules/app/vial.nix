{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.modules.vial.enable = lib.mkEnableOption "Enable vial";
  config = lib.mkIf config.modules.vial.enable {
    environment.systemPackages = with pkgs; [ vial ];
    users.groups.plugdev = { };
    services.udev = {
      packages = with pkgs; [
        qmk-udev-rules
        qmk_hid
        vial
        via
        qmk
      ];
    };
  };
}
