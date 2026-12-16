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
    "192.168.1.0/24"
    "172.16.0.0/12"
    "10.0.0.0/8"
    "kodikplayer.com"
    ".cdnlibs.org"
    "www.gravatar.com"
    "bybit.com"
    "drweb.com"
    "userapi.com"
    "nixos.wiki"
    ".vk.com"
    ".yandex.com"
    ".localdomain.com"
    ".ptr.network"
    ".lan"
    ".ru"
  ];
  llama-cpp-pascal =
    (pkgs-unstable.llama-cpp.override {
      cudaSupport = true;
      # CUDA 13 dropped Pascal (sm_61), so pin the CUDA 12 toolchain
      cudaPackages = pkgs-unstable.cudaPackages_12;
    }).overrideAttrs
      (
        finalAttrs: old: {
          version = "1.1.1";
          src = inputs.llama-cpp;
          npmDeps = null;

          nativeBuildInputs = builtins.filter (drv: drv != pkgs-unstable.npmHooks.npmConfigHook) (
            old.nativeBuildInputs or [ ]
          );

          preConfigure = ''
            prependToVar cmakeFlags "-DLLAMA_BUILD_COMMIT:STRING=v1.1.1"
          '';

          cmakeFlags = (old.cmakeFlags or [ ]) ++ [
            "-DCMAKE_CUDA_ARCHITECTURES=61"
            "-DLLAMA_BUILD_SERVER=ON"
          ];
        }
      );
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
      keepAlive = 900;
      models = {
        "HauhauCS/Qwen4-35B-A3B-Uncensored-HauhauCS-Balanced:Q4_K_P" = {
          hf = "HauhauCS/Qwen4-35B-A3B-Uncensored-HauhauCS-Balanced";
          file = "Qwen4-35B-A3B-Uncensored-HauhauCS-Balanced-Q4_K_P.gguf";
          settings = {
            load-mode = "none";
            no-mmproj = true;
            flash-attn = "on";
            jinja = true;
            cpu-moe = true;
            cpu-strict = 0;
            spec-type = "draft-mtp";
            spec-draft-n-max = 2;
            spec-draft-p-min = 0.5;
            n-gpu-layers = "all";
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
