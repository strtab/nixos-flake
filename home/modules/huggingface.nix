{ config, pkgs, ... }:
{
  home.sessionVariables = {
    HF_TOKEN = ''
      $(${pkgs.coreutils}/bin/cat ${config.age.secrets.hf-token.path})
    '';
  };
}
