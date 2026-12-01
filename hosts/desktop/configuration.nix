{
  config,
  inputs,
  pkgs-unstable,
  lib,
  ...
}:
let
  noProxy = lib.concatStringsSep "," [
    "localhost"
    "127.0.0.1"
    "192.168.1.1"
    "homelab"
    ".lan"
    ".localdomain.com"
    ".ptr.network"
    ".ru"
    "anilib.me"
    "kodikplayer.com"
    "video1.cdnlibs.org"
    "www.gravatar.com"
    "bybit.com"
    "stationx.mo"
    "drweb.com"
    "translate.yandex.com"
    "vk.com"
    "userapi.com"
    "nixos.wiki"
  ];
  llama-cpp-pascal =
    (pkgs-unstable.llama-cpp.override {
      cudaSupport = true;
      # CUDA 13 dropped Pascal (sm_61), so pin the CUDA 12 toolchain
      cudaPackages = pkgs-unstable.cudaPackages_12;
    }).overrideAttrs
      (old: {
        cmakeFlags = (old.cmakeFlags or [ ]) ++ [ "-DCMAKE_CUDA_ARCHITECTURES=61" ];
      });
in
{
  imports = [
    (inputs.import-tree "${inputs.self}/modules")
    (inputs.import-tree ./hardware)
    ./variables.nix
  ];

  environment.sessionVariables = {
    no_proxy = noProxy;
    NO_PROXY = noProxy;
  };

  modules = {
    common.enable = true;
    office.enable = true;
    games.enable = true;
    vial.enable = true;
    docker.enable = true;
    borgbackup.enable = true;
    hysteria = {
      useSecrets = true;
      enable = true;
    };
    llama-cpp = {
      enable = true;
      package = llama-cpp-pascal;
      ui = false;
      keepAlive = 1800;
      models = {
        "HauhauCS/Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive:Q4_K_P" = { # codding
          hf = "HauhauCS/Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive";
          file = "Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive-Q4_K_P.gguf";
          settings = {
            load-mode = "none";
            flash-attn = "on";
            no-mmproj = true;
            jinja = true;
            n-gpu-layers = 99;
            n-cpu-moe = 38;
            ctx-size = 262000;
            cpu-mask = "0xFE";
            cpu-strict = 1;
            threads = 7;
            ctk = "q8_0";
            ctv = "q8_0";
            ub = 1024;
            b = 2048;
            np = 1;
          };
        };
        "unsloth/LFM2.5-24B-A2B-GGUF:UD-Q4_K_XL" = { # faster responses
          hf = "unsloth/LFM2.5-24B-A2B-GGUF:UD-Q4_K_XL";
          settings = {
            load-mode = "mmap";
            no-mmproj = true;
            flash-attn = "on";
            ctx-size = 128000;
            jinja = true;
            cpu-strict = 1;
            n-cpu-moe = 30;
            cpu-mask = "0xFE";
            threads = 7;
            ctk = "q8_0";
            ctv = "q8_0";
            ub = 2048;
            b = 2048;
            np = 1;
          };
        };
      };
    };
  };

  home-manager.users."${config.var.username}" = import ./home.nix;
  system.stateVersion = "25.11";
}
