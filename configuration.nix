{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
  yaziCustom = inputs.yazi.packages.${system}.default.override {
    _7zz = pkgs._7zz-rar; # Support untuk ekstrak RAR
  };

  # shortcut: hash installer osu!install.exe di nix-gaming kedaluwarsa (ppy mengganti file);
  # hapus blok ini dan pakai gaming.osu-stable lagi setelah upstream memperbarui info.json.
  gaming = inputs.nix-gaming.packages.${system};
  osuStableSrc = pkgs.runCommand "osu-stable-pkg" {} ''
    cp -r ${inputs.nix-gaming}/pkgs/osu-stable $out
    chmod -R u+w $out
    echo '{"hash":"sha256-ja3NsJC7d9jaUzBR4BBVrPX9fr7PTDubXvvTLQ6zi4o="}' > $out/info.json
  '';
  osuStable = pkgs.callPackage osuStableSrc {
    inherit (gaming) osu-mime proton-osu-bin umu-launcher-git;
    wine = gaming.wine-osu;
    wine-discord-ipc-bridge = gaming.wine-discord-ipc-bridge.override {wine = gaming.wine-osu;};
  };
in {
  imports = [
    ./tmux.nix
    ./hardware-configuration.nix
    ./agents.nix
    inputs.mangowm.nixosModules.mango
  ];

  boot.loader = {
    efi.canTouchEfiVariables = true;
    limine = {
      enable = true;
      maxGenerations = 10;
    };
  };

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

  time.timeZone = "Asia/Jakarta";

  i18n.defaultLocale = "en_US.UTF-8";

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    lowLatency.enable = true;
  };
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };
  services.libinput.enable = true;
  services.printing.enable = true;
  services.udisks2.enable = true;
  services.fwupd.enable = true;
  services.fstrim.enable = true;
  services.thermald.enable = true;
  services.gvfs.enable = true;
  services.cloudflare-warp.enable = true;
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
  services.tailscale = {
    enable = true;
    extraSetFlags = ["--accept-dns=false"];
  };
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
      CPU_SCALING_GOVERNOR_ON_AC = "schedutil";
      CPU_SCALING_GOVERNOR_ON_BAT = "schedutil";
      CPU_SCALING_GOVERNOR_ON_SAV = "schedutil";
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      CPU_ENERGY_PERF_POLICY_ON_SAV = "power";
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 90;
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
    pd.enable = true;
    package = pkgs.tlp.override {enableRDW = config.networking.networkmanager.enable;};
  };

  users.users."nnonne" = {
    isNormalUser = true;
    description = "nnonne";
    createHome = true;
    extraGroups = ["networkmanager" "wheel" "video" "kvm" "docker"];
    shell = pkgs.zsh;
  };

  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    inputs.helium-flake.overlays.default
    inputs.claude-code.overlays.default
  ];

  environment.variables.GTK_THEME = "catppuccin-mocha-blue-standard";
  environment.variables.XCURSOR_THEME = "Catppuccin-Mocha-Blue";
  environment.variables.XCURSOR_SIZE = "24";

  nixpkgs.config.packageOverrides = pkgs: {
    catppuccin-gtk = pkgs.catppuccin-gtk.override {
      accents = ["blue"];
      size = "standard";
      variant = "mocha";
    };
  };

  environment.systemPackages = with pkgs; [
    wget
    pipewire
    wireplumber
    wl-clipboard
    wl-clip-persist
    nbfc-linux
    git
    gh
    neovim
    ripgrep
    nodejs
    gcc
    tree-sitter
    devenv
    kitty
    foot
    mpv
    fuzzel
    fnott
    swaylock-effects
    lxqt.lxqt-policykit
    udiskie
    cliphist
    swayidle
    easyeffects
    pcmanfm
    libnotify
    wayfreeze
    grim
    slurp
    brightnessctl
    playerctl
    gammastep
    starship
    zoxide
    fzf
    duf
    eza
    dua
    fd
    bat
    lazygit
    bluetui
    wiremix
    fastfetch
    impala
    delta
    mediainfo
    trash-cli
    exiftool
    p7zip
    gnutar
    gzip
    xz
    bzip2
    zstd
    lz4
    poppler-utils
    glib
    jq
    helium
    yaziCustom
    nixd
    alejandra
    lua-language-server
    lua
    prettier
    tombi
    yaml-language-server
    vscode-json-languageserver
    devenv
    catppuccin-gtk
    catppuccin-cursors.mochaBlue
    claude-code
    osuStable
    tty-clock
    bottom
    (callPackage ./limusic.nix {})
    xarchiver
    python3
    wireguard-tools
    procs
    unzip
    xdg-utils
    perlPackages.FileMimeInfo # xdg-open (mode generic) butuh `mimetype`
    vesktop
    kdePackages.fcitx5-configtool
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
    path = [pkgs.kmod];
    script = "${pkgs.nbfc-linux}/bin/nbfc_service --config-file '/etc/nbfc/nbfc.json'";
    wantedBy = ["multi-user.target"];
  };

  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-wlr];
  };

  virtualisation.docker = {
    enable = true;
    storageDriver = "btrfs";
  };

  # Enable MangoWM
  programs.mango.enable = true;

  environment.loginShellInit = ''
    if [ "$(tty)" = /dev/tty1 ]; then
      eval "$(systemctl --user show-environment | while IFS='=' read -r key value; do
        case "$key" in
          XDG_DATA_DIRS|XDG_CONFIG_DIRS|PATH)
            printf 'export %s=%q\n' "$key" "$value"
            ;;
        esac
      done)"
      exec mango
    fi
  '';

  fonts.packages = with pkgs; [
    udev-gothic-nf
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];
  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      sansSerif = ["Noto Sans CJK JP"];
      serif = ["Noto Serif CJK JP"];
      monospace = ["UdevGothic NF"];
    };
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
      }
    ];
  };

  programs.zsh = {
    enable = true;
    enableCompletion = false;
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

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    connect-timeout = 5;
    stalled-download-timeout = 10;
    narinfo-cache-negative-ttl = 300;
    fallback = true;
    extra-substituters = ["https://nix-gaming.cachix.org"];
    extra-trusted-public-keys = ["nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="];
  };

  programs.steam.platformOptimizations.enable = true;
  programs.gamemode.enable = true; # osu-stable memanggil gamemode lewat D-Bus
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nix.optimise = {
    automatic = true;
    dates = ["weekly"];
  };

  services.xserver.videoDrivers = [
    "modesetting"
    "nvidia"
  ];
  services.xserver.desktopManager.runXdgAutostartIfNone = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # osu-stable (wine/proton) butuh driver GL 32-bit
    extraPackages = with pkgs; [
      intel-media-driver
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
  security.rtkit.enable = true;
  security.pam.services.swaylock = {};

  systemd.tmpfiles.rules = [
    "d      /home/nnonne/Downloads    0755  nnonne  wheel  -    -"
    "h      /home/nnonne/Downloads    -     -       -      -    +C"
  ];

  # hardware-configuration.nix dilarang diedit; opsi list di-merge oleh module system.
  fileSystems =
    lib.genAttrs ["/" "/home" "/nix"] (_: {options = ["compress=zstd" "noatime"];})
    // {
      "/mnt/harddrive".options = ["x-systemd.automount" "x-systemd.idle-timeout=60"];
    };

  # zswap: cache terkompresi di depan swapfile yang sudah ada.
  boot.kernelParams = [
    "zswap.enabled=1"
    "zswap.compressor=zstd"
    "zswap.max_pool_percent=20"
  ];

  services.journald.settings.Journal.SystemMaxUse = "200M";

  documentation.nixos.enable = false;

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [fcitx5-mozc];
    fcitx5.waylandFrontend = true;
  };

  system.stateVersion = "26.11";
}
