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
      # allowUnsupportedSystem = true;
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
    "org.fcitx.Fcitx5"
    "mpv"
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
  ];

  hiddenEntries = lib.genAttrs appsToHide (name: {
    name = name;
    # exec = "";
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
    # TERMCMD = "foot --class=file_chooser";
    GTK_THEME = "vague-gtk";
  };

  xdg.configFile = baseConfigs;
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  programs.git = {
    enable = true;
    settings = {
      include.path = "~/.config/git/config.secret";
      includeIf."gitdir:~/projects/work/".path = "~/.config/git/config-work.secret";
    };
  };
  programs.gh.enable = true;

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      ignoreUserConfig = true;
      addons = with pkgs; [
        fcitx5-mozc
      ];
      settings = {
        inputMethod = {
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "keyboard-us";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "mozc";
        };
      };
    };
  };

  services.lxqt-policykit-agent.enable = true;
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };
  services.easyeffects.enable = true;
  services.cliphist = {
    enable = true;
    allowImages = true;
  };
  services.swayidle.enable = true;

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
    # npm-groovy-lint
    pkgsUnstable.tombi
    pkgsUnstable.kulala-fmt

    pkgsUnstable.kitty
    foot
    mpv
    fuzzel
    fnott
    mako
    wbg
    swaylock-effects
    # libreoffice-collabora #TODO

    libnotify
    wayfreeze
    grim
    slurp
    brightnessctl
    playerctl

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

  ];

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
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  xdg.desktopEntries = hiddenEntries;
}
