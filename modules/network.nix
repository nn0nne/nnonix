{
  networking = {
    hostName = "nnonix";
    networkmanager = {
      enable = false;
      wifi.backend = "iwd";
    };
    wireless = {
      iwd.enable = true;
      enable = false;
    };
  };

  services.cloudflare-warp.enable = true;
  services.tailscale = {
    enable = true;
    extraSetFlags = ["--accept-dns=false"];
  };

  services.openssh.enable = true;

  networking.firewall.allowedTCPPorts = [22];
  networking.firewall.allowedUDPPorts = [];
  networking.wg-quick.interfaces = {
    wg0 = {
      autostart = false;
      configFile = "/secret/wg0.conf";
    };
  };
}
