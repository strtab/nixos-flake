{ pkgs, ... }:
let
  open = pkgs.writeShellScriptBin "open" ''
    #/usr/bin/env sh
    if [[ -z $1 ]]; then
      setsid -f gio open . 2>/dev/null
    fi
    for i in $@; do
      setsid -f gio open $i 2>/dev/null
    done
  '';
in
{
  hardware.enableRedistributableFirmware = true;

  programs = {
    nano.enable = false;
    dconf.enable = true;

    appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs =
          p: with p; [
            zstd
            fontconfig
            freetype
            dbus
            libGL
            libxcb
            libxcb-cursor
            libxcb-wm
            libxcb-image
            libxcb-keysyms
            libxcb-render-util
            qt6.qtwayland
            libxkbcommon
          ];
      };
    };
  };

  documentation = {
    enable = true;
    man.enable = true;
    man.cache.enable = false; # enable if you want to use apropos(1)

    doc.enable = false;
    dev.enable = false;
    info.enable = false;
    nixos.enable = false;
  };

  # enable zsh autocompletion for system packages (systemd, etc)
  environment.pathsToLink = [ "/share/zsh" ];

  environment.variables = {
    "_JAVA_OPTIONS" = "-Dawt.useSystemAAFontSettings=lcd";
  };

  environment.systemPackages = with pkgs; [
    ripgrep
    neovim
    tree
    open
    glib
    git
    xxd
    fd
    jq
    pv

    # system
    uutils-coreutils-noprefix
    linuxPackages.cpupower
    dmidecode
    powerstat
    usbutils
    pciutils
    hwinfo
    pstree
    s-tui

    # fs/files
    smartmontools
    btrfs-progs
    exfatprogs
    e2fsprogs
    parted
    ntfs3g
    exfat
    file
    lsof
    ncdu

    # media utils
    ffmpeg
    yt-dlp
    ytmdl

    # arcivers
    p7zip
    unrar
    unzip
    unar
    gzip
    zip

    # development
    wrapGAppsHook4
    pkg-config
    luarocks
    python3
    gnumake
    openssl
    nodejs
    rustc
    dotnetCorePackages.sdk_10_0
    cargo-tauri
    cargo
    cmake
    lua
    jdk
    gcc
    go
  ];
}
