{ pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      inter
      vista-fonts
      corefonts
      noto-fonts-color-emoji # replaces twemoji-color-font
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts
      nerd-fonts.jetbrains-mono
      geist-font
    ];

    fontconfig.defaultFonts = {
      monospace = [
        "Geist Mono Medium"
        "JetBrainsMono Nerd Font"
        "Roboto Mono"
        "Noto Color Emoji"
      ];
      sansSerif = [
        "Inter"
        "Noto Sans"
        "Noto Color Emoji"
      ];
      serif = [
        "Tex Gyre Schola"
        "Noto Serif"
        "Noto Color Emoji"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
