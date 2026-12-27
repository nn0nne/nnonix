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
    };
  };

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
    extra-substituters = ["https://nix-gaming.cachix.org"];
    extra-trusted-public-keys = ["nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="];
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
      "/mnt/harddrive".options = ["x-systemd.automount" "x-systemd.idle-timeout=60"];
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
  };
  nix.daemonCPUSchedPolicy = "batch";
  nix.daemonIOSchedClass = "idle";
  systemd.services.nix-daemon.serviceConfig.CPUQuota = "600%";
}
