{
  lib,
  pkgs,
  ...
}: {
  services.samba = {
    package = pkgs.samba4Full; # punya mDNS, dipakai "multicast dns register"
    enable = true;
    openFirewall = true;
  };
  # smb.conf ditulis tangan; services.samba.settings jadi tidak dipakai.
  environment.etc."samba/smb.conf".source = lib.mkForce ./smb.conf;
  systemd.services.samba-smbd.restartTriggers = [./smb.conf];
  systemd.services.samba-nmbd.restartTriggers = [./smb.conf];
  services.avahi = {
    enable = true;
    # izinkan smbd mendaftarkan service-nya
    settings.publish = {
      disable-publishing = false;
      disable-user-service-publishing = false;
      publish-addresses = true;
    };
  };
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
