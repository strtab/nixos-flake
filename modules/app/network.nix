{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    openvpn
    openssh

    freerdp
    samba

    inetutils
    dnsutils
    curlFull
    tcpdump
    sshfs
    rsync
    wget
    nmap
    dig
  ];
}
