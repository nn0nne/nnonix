{
  config,
  lib,
  pkgs,
  ...
}: let
  dotfiles = "${config.home.homeDirectory}/nnonix/.config";

  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;

  configs = [
    "bat"
    "bottom"
    "delta"
    "eza"
    "fastfetch"
    "fnott"
    "foot"
    "fuzzel"
    "gammastep"
    "kitty"
    "lazygit"
    "mango"
    "mpv"
    "nvim"
    "ripgrep"
    "swaylock"
    "yazi"
    "zsh"
    "starship.toml"
    "tmux"
  ];

  baseConfigs = builtins.listToAttrs (
    map (name: {
      inherit name;
      value = {
        source = create_symlink "${dotfiles}/${name}";
        recursive = true;
      };
    })
    configs
  );

  appsToHide = [
    "nvim"
    "org.neovim.nvim"
    "org.fcitx.fcitx5-migrator"
    "mpv"
    "org.fcitx.Fcitx5"
    "kitty"
    "kbd-layout-viewer5"
    "footclient"
    "foot"
    "foot-server"
    "fnott"
    "fcitx5-configtool"
    "com.cloudflare.WarpTaskbar"
    "nixos-manual"
    "yazi"
    "nvidia-settings"
    "math"
    "base"
    "calc"
    "draw"
    "impress"
    "writer"
    "pcmanfm-desktop-pref"
    "gammastep-indicator"
    "bottom"
    "xarchiver"
  ];

  hiddenEntries = lib.genAttrs appsToHide (name: {
    name = name;
    settings = {
      NoDisplay = "true";
    };
  });
in {
  imports = [./pi.nix];

  programs.home-manager.enable = true;

  home.username = "nnonne";
  home.homeDirectory = "/home/nnonne";
  home.stateVersion = "26.11";

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    name = "catppuccin-mocha-blue-cursors";
    package = pkgs.catppuccin-cursors.mochaBlue;
    size = 24;
  };

  gtk = {
    enable = true;
    theme.name = "catppuccin-mocha-blue-standard";
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.catppuccin-papirus-folders.override {
        flavor = "mocha";
        accent = "blue";
      };
    };
  };

  xdg.configFile = baseConfigs;

  # Stub hidden entries shadow the real .desktop (per-user profile wins) and have
  # no Exec, so any app used as a mime default needs its Exec restated here.
  xdg.desktopEntries =
    hiddenEntries
    // {
      mpv = hiddenEntries.mpv // {exec = "mpv --player-operation-mode=pseudo-gui -- %U";};
    };

  xdg.mimeApps = let
    browser = "helium.desktop";
    player = "mpv.desktop";
  in {
    enable = true;
    defaultApplications =
      {
        "text/html" = browser;
        "application/pdf" = browser;
        "x-scheme-handler/http" = browser;
        "x-scheme-handler/https" = browser;
        "x-scheme-handler/about" = browser;
        "x-scheme-handler/unknown" = browser;
      }
      // lib.genAttrs [
        "video/mp4"
        "video/mpeg"
        "video/x-matroska"
        "video/matroska" # nama baru di shared-mime-info; xdg-open pakai ini
        "video/webm"
        "audio/mpeg"
        "audio/x-wav"
        "audio/wav"
        "audio/vnd.wave"
        "audio/flac"
        "audio/ogg"
        "image/gif"
      ] (_: player);
  };
}
