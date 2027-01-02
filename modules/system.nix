{
  lib,
  pkgs,
  ...
}: {
  boot.loader = {
    efi.canTouchEfiVariables = true;
    limine = {
      enable = true;
      maxGenerations = 10;
      # Catppuccin Mocha, aksen blue (nilai dari github.com/catppuccin/limine)
      style = {
        wallpapers = []; # tanpa wallpaper: latar polos warna base
        interface = {
          branding = "";
          brandingColor = "89b4fa";
          helpColor = "89b4fa";
          helpColorBright = "89b4fa";
          helpHidden = true;
        };
        graphicalTerminal = {
          palette = "1e1e2e;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4";
          brightPalette = "585b70;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4";
          background = "1e1e2e";
          foreground = "cdd6f4";
          brightBackground = "585b70";
          brightForeground = "cdd6f4";
        };
      };
    };
  };

  # TTY: hanya warna 0 (latar) yang diganti ke Mocha base, 15 lainnya default kernel.
  console.colors = [
    "1e1e2e"
    "aa0000"
    "00aa00"
    "aa5500"
    "0000aa"
    "aa00aa"
    "00aaaa"
    "aaaaaa"
    "555555"
    "ff5555"
    "55ff55"
    "ffff55"
    "5555ff"
    "ff55ff"
    "55ffff"
    "ffffff"
  ];

  # Kernel stable terbaru, bukan LTS bawaan nixpkgs.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  time.timeZone = "Asia/Jakarta";

  i18n.defaultLocale = "en_US.UTF-8";

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };
  services.printing.enable = true;
  services.udisks2.enable = true;
  services.fwupd.enable = true;
  services.fstrim.enable = true;
  services.gnome.gnome-keyring.enable = true;

  users.users."nnonne" = {
    isNormalUser = true;
    description = "nnonne";
    createHome = true;
    extraGroups = ["networkmanager" "wheel" "video" "kvm" "docker"];
    shell = pkgs.zsh;
  };

  nixpkgs.config.allowUnfree = true;

  virtualisation.docker = {
    enable = true;
    storageDriver = "btrfs";
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  programs.zsh = {
    enable = true;
    enableCompletion = false;
  };

  environment.sessionVariables.ZDOTDIR = "$HOME/.config/zsh";

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    connect-timeout = 5;
    stalled-download-timeout = 10;
    narinfo-cache-negative-ttl = 300;
    fallback = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nix.optimise = {
    automatic = true;
    dates = ["weekly"];
  };

  systemd.tmpfiles.rules = [
    "d      /home/nnonne/Downloads    0755  nnonne  wheel  -    -"
    "h      /home/nnonne/Downloads    -     -       -      -    +C"
  ];

  # hardware-configuration.nix dilarang diedit; opsi list di-merge oleh module system.
  fileSystems =
    lib.genAttrs ["/" "/home" "/nix"] (_: {options = ["compress=zstd" "noatime"];})
    // {
      "/mnt/harddrive".options = ["x-systemd.automount"];
    };

  # zswap: cache terkompresi di depan swapfile yang sudah ada.
  boot.kernelParams = [
    "zswap.enabled=1"
    "zswap.compressor=zstd"
    "zswap.max_pool_percent=20"
    "zswap.shrinker_enabled=1"
  ];

  services.journald.settings.Journal.SystemMaxUse = "200M";

  documentation.nixos.enable = false;

  # Batasi build nix supaya laptop tidak kepanasan (maks. 6 dari 12 thread).
  nix.settings = {
    max-jobs = 2;
    cores = 3;
    extra-substituters = ["https://yazi.cachix.org"];
    extra-trusted-public-keys = ["yazi.cachix.org-1:Dcdz63NZKfvUCbDGngQDAZq6kOroIrFoyO064uvLh8k="];
  };
  nix.daemonCPUSchedPolicy = "batch";
  nix.daemonIOSchedClass = "idle";
  systemd.services.nix-daemon.serviceConfig.CPUQuota = "600%";
}
