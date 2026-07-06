{
  config,
  pkgs,
  inputs,
  ...
}:

let
  pkgsUnstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config = {
      allowUnfree = true;
      # allowUnsupportedSystem = true;
    };
  };
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.mangowm.nixosModules.mango
  ];

  boot.loader = {
    efi.canTouchEfiVariables = true;
    limine = {
      enable = true;
      maxGenerations = 10;
    };
  };
  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "nnonix";
  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
  };
  networking.wireless.iwd.enable = true;
  networking.wireless.enable = false;

  time.timeZone = "Asia/Jakarta";

  i18n.defaultLocale = "en_US.UTF-8";

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  # services.tailscale.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp; # The faster C++ rewrite
  };
  services.libinput.enable = true;
  services.printing.enable = true;
  services.displayManager.ly = {
    enable = true;
    settings = {
      session_log = ".local/state/ly-session.log";
    };
  };
  # services.displayManager.sessionPackages = [
  #   (
  #     (pkgs.writeTextDir "share/wayland-sessions/mango.desktop" ''
  #       [Desktop Entry]
  #       Name=Mango
  #       Comment=Mango Wayland Compositor
  #       Exec=${pkgsUnstable.mangowc}/bin/mango
  #       Type=Application
  #     '')
  #     // {
  #       providedSessions = [ "mango" ];
  #     }
  #   )
  # ];
  services.openssh = {
    enable = true;
    extraConfig = ''
      Match User *
        ForceCommand systemd-inhibit --who="SSH Session" --why="Active remote developer" --what=idle --mode=block $SHELL -c "$SSH_ORIGINAL_COMMAND"
    '';
  };
  services.udisks2.enable = true;
  services.fwupd.enable = true;
  services.fstrim.enable = true;
  services.thermald.enable = true;
  services.gvfs.enable = true;
  services.cloudflare-warp.enable = true;
  services.tlp = {
    enable = true;
    settings = {
      TLP_ENABLE = 1;
      TLP_DISABLE_DEFAULTS = 0;
      TLP_WARN_LEVEL = 3;
      TLP_MSG_COLORS = "91 93 1 92";
      TLP_AUTO_SWITCH = 0;
      # TLP_PROFILE_AC="SAV"; # for 1.10.0
      # TLP_PROFILE_BAT="SAV"; # for 1.10.0
      # TLP_PROFILE_DEFAULT="SAV"; # for 1.10.0
      TLP_DEFAULT_MODE = "BAL";
      TLP_PERSISTENT_DEFAULT = 0;
      TLP_PS_IGNORE = "";

      SOUND_POWER_SAVE_ON_AC = 1;
      SOUND_POWER_SAVE_ON_BAT = 1;
      SOUND_POWER_SAVE_CONTROLLER = "Y";

      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80;
      START_CHARGE_THRESH_BAT1 = 75;
      STOP_CHARGE_THRESH_BAT1 = 80;
      RESTORE_THRESHOLDS_ON_BAT = 1;

      DISK_DEVICES = "nvme0n1 sda";
      DISK_APM_LEVEL_ON_AC = "254 254";
      DISK_APM_LEVEL_ON_BAT = "128 128";
      DISK_APM_CLASS_DENYLIST = "usb ieee1394";
      DISK_SPINDOWN_TIMEOUT_ON_AC = "0 0";
      DISK_SPINDOWN_TIMEOUT_ON_BAT = "0 0";
      DISK_IOSCHED = "mq-deadline mq-deadline";
      SATA_LINKPWR_ON_AC = "med_power_with_dipm";
      SATA_LINKPWR_ON_BAT = "med_power_with_dipm";
      SATA_LINKPWR_DENYLIST = "host1";
      AHCI_RUNTIME_PM_ON_AC = "on";
      AHCI_RUNTIME_PM_ON_BAT = "auto";
      AHCI_RUNTIME_PM_TIMEOUT = 15;

      DISK_IDLE_SECS_ON_AC = 0;
      DISK_IDLE_SECS_ON_BAT = 2;
      MAX_LOST_WORK_SECS_ON_AC = 15;
      MAX_LOST_WORK_SECS_ON_BAT = 60;

      # INTEL_GPU_POWER_PROFILE_ON_AC="power_saving"; # for 1.10.0
      # INTEL_GPU_POWER_PROFILE_ON_BAT="power_saving"; # for 1.10.0
      # INTEL_GPU_POWER_PROFILE_ON_SAV="power_saving"; # for 1.10.0

      NMI_WATCHDOG = 0;

      WIFI_PWR_ON_AC = "on";
      WIFI_PWR_ON_BAT = "on";
      WOL_DISABLE = "Y";

      PLATFORM_PROFILE_ON_AC = "balanced";
      PLATFORM_PROFILE_ON_BAT = "low-power";
      PLATFORM_PROFILE_ON_SAV = "low-power";
      MEM_SLEEP_ON_AC = "s2idle";
      MEM_SLEEP_ON_BAT = "deep";

      CPU_DRIVER_OPMODE_ON_AC = "passive";
      CPU_DRIVER_OPMODE_ON_BAT = "passive";
      CPU_DRIVER_OPMODE_ON_SAV = "passive";
      CPU_SCALING_GOVERNOR_ON_AC = "powersave";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_SCALING_GOVERNOR_ON_SAV = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_SAV = "power";
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 80;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 80;
      CPU_MIN_PERF_ON_SAV = 0;
      CPU_MAX_PERF_ON_SAv = 60;
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;
      CPU_BOOST_ON_SAV = 0;
      CPU_HWP_DYN_BOOST_ON_AC = 1;
      CPU_HWP_DYN_BOOST_ON_BAT = 0;
      CPU_HWP_DYN_BOOST_ON_SAV = 0;

      DEVICES_TO_DISABLE_ON_STARTUP = "nfc wwan";
      DEVICES_TO_ENABLE_ON_STARTUP = "wifi bluetooth";

      DEVICES_TO_DISABLE_ON_LAN_CONNECT = "wifi wwan";
      DEVICES_TO_DISABLE_ON_WIFI_CONNECT = "wwan";
      DEVICES_TO_DISABLE_ON_WWAN_CONNECT = "wifi";

      RUNTIME_PM_ON_AC = "auto";
      RUNTIME_PM_ON_BAT = "auto";

      RUNTIME_PM_DENYLIST = "11:22.3 44:55.6";
      RUNTIME_PM_DRIVER_DENYLIST = "mei_me nouveau radeon xhci_hcd";
      RUNTIME_PM_ENABLE = "11:22.3";
      RUNTIME_PM_DISABLE = "44:55.6";
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "default";

      USB_AUTOSUSPEND = 1;
      USB_DENYLIST = "1111:2222 3333:4444";
      USB_EXCLUDE_AUDIO = 1;
      USB_EXCLUDE_BTUSB = 1;
      USB_EXCLUDE_PHONE = 1;
      USB_EXCLUDE_PRINTER = 1;
      USB_EXCLUDE_WWAN = 0;
      USB_ALLOWLIST = "5555:6666 7777:8888";
    };
    pd = {
      enable = true;
    };
    package = pkgs.tlp.override { enableRDW = config.networking.networkmanager.enable; };
  };

  users.users."nnonne" = {
    isNormalUser = true;
    description = "nnonne";
    createHome = true;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "kvm"
    ];
    shell = pkgs.zsh;
  };

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    wget
    pipewire
    wireplumber
    inputs.helium.packages.${pkgs.system}.default
    wl-clipboard
    nbfc-linux
    # pkgsUnstable.mangowc
  ];

  environment.etc."nbfc/nbfc.json".text = ''
    {"SelectedConfigId": "Acer Nitro AN515-57"}
  '';

  environment.sessionVariables = {
    ZDOTDIR = "$HOME/.config/zsh";
    LIBVA_DRIVER_NAME = "iHD";
  };

  systemd.services.nbfc_service = {
    enable = true;
    description = "NoteBook FanControl service";
    serviceConfig.Type = "simple";
    path = [ pkgs.kmod ];

    script = "${pkgs.nbfc-linux}/bin/nbfc_service --config-file '/etc/nbfc/nbfc.json'";

    wantedBy = [ "multi-user.target" ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fantasque-sans-mono
  ];
  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      sansSerif = [ "Noto Sans CJK JP" ];
      serif = [ "Noto Serif CJK JP" ];
      monospace = [ "FantasqueSansM Nerd Font" ];
    };
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  programs.dconf.enable = true;
  programs.mango.enable = true;
  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;
  programs.zsh = {
    enable = true;
    enableCompletion = false;
  };
  programs.obs-studio = {
    enable = true;
    package = (
      pkgs.obs-studio.override {
        cudaSupport = true;
      }
    );

    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
      obs-gstreamer
      obs-vkcapture
    ];
  };
  programs.obs-studio.enableVirtualCamera = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
    # allowedUDPPorts = [ ... ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        FastConnectable = "true";
        Experimental = "true";
      };
      Policy = {
        AutoEnable = "true";
      };
    };
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };
  nix.extraOptions = ''
    !include /home/nnonne/.config/nix/nix.conf
  '';
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  services.xserver.videoDrivers = [
    "modesetting"
    "nvidia"
  ];
  services.xserver.desktopManager.runXdgAutostartIfNone = true;
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver # For Broadwell (2014) or newer processors. LIBVA_DRIVER_NAME=iHD
      intel-vaapi-driver # For older processors. LIBVA_DRIVER_NAME=i965
    ];
  };
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    nvidiaSettings = true;
    dynamicBoost.enable = true;
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      nvidiaBusId = "PCI:1:0:0";
      intelBusId = "PCI:0:2:0";
    };
  };

  security.polkit.enable = true;
  security.pam.services.swaylock = { };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = with pkgsUnstable; [
      xdg-desktop-portal-termfilechooser
      pkgs.xdg-desktop-portal-gtk
    ];
    config.common = {
      "org.freedesktop.impl.portal.FileChooser" = "termfilechooser";
      "org.freedesktop.impl.portal.Settings" = "gtk";
    };
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024;
    }
  ];

  systemd.tmpfiles.rules = [
    "d      /home/nnonne/Downloads    0755  nnonne  wheel  -    -"
    "h      /home/nnonne/Downloads    -     -       -      -    +C"
  ];

  # If you want nvidia seperated on a different nix-build
  # specialisation = {
  #   nvidia.configuration = {
  #     services.xserver.videoDrivers = [ "nvidia" ];
  #     hardware.graphics.enable = true;
  #     hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.stable;
  #     hardware.nvidia.modesetting.enable = true;
  #     hardware.nvidia.open = false;
  #     hardware.nvidia.prime = {
  #       sync.enable = true;
  #       nvidiaBusId = "PCI:1:0:0";
  #       intelBusId = "PCI:0:2:0";
  #     };
  #   };
  # };

  fileSystems."/mnt/harddrive" = {
    device = "/dev/disk/by-uuid/7AFEF567FEF51C57";
    fsType = "ntfs3";
    options = [
      "uid=1000"
      "gid=100"
      "rw"
      "nofail"
    ];
  };

  system.stateVersion = "26.05";
}
