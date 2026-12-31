{
  inputs,
  pkgs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
  yaziCustom = inputs.yazi.packages.${system}.default.override {
    _7zz = pkgs._7zz-rar; # Support untuk ekstrak RAR
  };
in {
  nixpkgs.overlays = [
    inputs.helium-flake.overlays.default
    inputs.claude-code.overlays.default
  ];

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
    # devenv
    # shortcut: hapus override ini begitu nixpkgs#607650 masuk nixos-unstable.
    (devenv.override {
      nixVersions =
        pkgs.nixVersions
        // {
          nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (_: _: {libgit2 = pkgs.libgit2;});
        };
    })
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
    catppuccin-gtk
    catppuccin-cursors.mochaBlue
    claude-code
    tty-clock
    bottom
    (callPackage ../pkgs/limusic.nix {})
    xarchiver
    python3
    wireguard-tools
    procs
    unzip
    xdg-utils
    perlPackages.FileMimeInfo # xdg-open (mode generic) butuh `mimetype`
    inputs.yapfast.packages.${system}.default
    kdePackages.fcitx5-configtool
    lm_sensors
    onlyoffice-desktopeditors
  ];
}
