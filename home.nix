{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

let
  pkgsUnstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config = {
      allowUnfree = true;
    };
  };

  dotfiles = "${config.home.homeDirectory}/dots/nnonix-dots/config";

  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;

  configs = [
    "nvim"
    "mango"
    "kitty"
    "foot"
    "fuzzel"
    "yazi"
    "zsh"
    "starship.toml"
    "bat"
    "bluetui"
    "btop"
    "fastfetch"
    "fnott"
    "lazygit"
    "mako"
    "mpv"
    "opencode"
    "swaylock"
  ];

  baseConfigs = builtins.listToAttrs (
    map (name: {
      inherit name;
      value = {
        source = create_symlink "${dotfiles}/${name}";
        recursive = true;
      };
    }) configs
  );

  appsToHide = [
    "nvim"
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
    "btop"
    "com.cloudflare.WarpTaskbar"
    "nixos-manual"
    "yazi"
    "com.github.wwmm.easyeffects"
    "nvidia-settings"
    "math"
    "base"
    "calc"
    "draw"
    "impress"
    "writer"
    "pcmanfm-desktop-pref"
  ];

  hiddenEntries = lib.genAttrs appsToHide (name: {
    name = name;
    settings = {
      NoDisplay = "true";
    };
  });

in
{
  home.username = "nnonne";
  home.homeDirectory = "/home/nnonne";
  home.stateVersion = "26.05";
  home.sessionVariables = {
    GTK_THEME = "vague-gtk";
  };

  xdg.configFile = baseConfigs // {
    "xdg-desktop-portal-termfilechooser/config" = {
      enable = true;
      force = true;
      text = ''
        [filechooser]
        cmd=${pkgs.xdg-desktop-portal-termfilechooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
        default_dir=$HOME/Downloads
        env=TERMCMD=foot --app-id="filepicker" -e
        open_mode=suggested
        save_mode=suggested
      '';
    };
  };
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    templates = null;
    publicShare = null;
  };

  programs.git = {
    enable = true;
    settings = {
      include.path = "~/.config/git/config.secret";
    };
  };
  programs.gh.enable = true;

  home.packages = with pkgs; [

    neovim
    ripgrep
    nodejs
    gcc
    tree-sitter
    pkgsUnstable.astro-language-server
    typescript-language-server
    pkgsUnstable.tailwindcss-language-server
    pkgsUnstable.vscode-langservers-extracted # HTML/CSS/JSON/ESLint
    pkgsUnstable.biome
    pkgsUnstable.lua-language-server
    prettier
    prettierd
    eslint_d
    # jsonlint
    # markuplint
    # gradle-language-server
    # npm-groovy-lint
    groovy-language-server
    stylelint
    pyright
    pkgsUnstable.ruff
    bash-language-server
    beautysh
    shellcheck
    dotenv-linter
    marksman
    pkgsUnstable.markdownlint-cli2
    yaml-language-server
    yamllint
    nil
    nixfmt-rs
    pkgsUnstable.tombi
    pkgsUnstable.kulala-fmt

    devenv

    pkgsUnstable.kitty
    foot
    mpv
    fuzzel
    fnott
    mako
    wbg
    swaylock-effects
    lxqt.lxqt-policykit
    udiskie
    cliphist
    swayidle
    pkgsUnstable.easyeffects
    (pkgsUnstable.qt6Packages.fcitx5-with-addons.override {
      addons = with pkgsUnstable; [
        fcitx5-mozc
      ];
    })
    libreoffice-fresh
    pcmanfm

    osu-lazer-bin
    etterna

    libnotify
    wayfreeze
    grim
    slurp
    brightnessctl
    playerctl
    wl-gammarelay-rs

    starship
    zoxide
    pkgsUnstable.fzf
    duf
    eza
    pkgsUnstable.dua
    fd
    bat
    pkgsUnstable.lazygit
    bluetui
    btop
    pkgsUnstable.fastfetch
    pkgsUnstable.opencode
    impala
    delta
    wlr-randr
    mediainfo
    trash-cli
    rich-cli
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
    yazi
    jq

  ];

  home.pointerCursor = {
    name = "Kitty";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.runCommand "local-kitty-cursor" { } ''
      mkdir -p $out/share/icons
      ln -s /home/nnonne/dots/nnonix-dots/extras/Kitty $out/share/icons/Kitty
    '';
  };

  gtk = {
    enable = true;
    theme = {
      name = "vague-gtk";
      package = pkgs.buildEnv {
        name = "vague-gtk";
        paths = [
          (pkgs.stdenvNoCC.mkDerivation {
            pname = "vague-gtk";
            version = "main";

            src = pkgs.fetchFromGitHub {
              owner = "vague-theme";
              repo = "vague-gtk";
              rev = "main";
              sha256 = "sha256-e76bW8cKjiIwmb6e7/wbXfoB4Fwu8SOs1gLrtzqQRe4=";
            };

            dontBuild = true;

            installPhase = ''
              mkdir -p $out/share/themes/vague-gtk
              cp -r * $out/share/themes/vague-gtk/
            '';
          })
        ];
      };
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = (pkgs.papirus-icon-theme.override { color = "black"; });
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  xdg.desktopEntries = hiddenEntries // {
    pcmanfm = {
      type = "Application";
      icon = "${config.home.homeDirectory}/.icons/Papirus-Dark/24x24/apps/folder_doc_q4os_startmenu.svg";
      name = "PCMan File Manager";
      genericName = "File Manager";
      comment = "Browse the file system and manage the files";
      categories = [
        "GTK"
        "System"
        "Core"
        "FileTools"
        "FileManager"
      ];
      exec = "env GTK_THEME=Adwaita:dark pcmanfm %U";
      startupNotify = true;
      terminal = false;
    };
  };
}
