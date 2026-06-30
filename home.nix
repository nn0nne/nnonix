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
in
{
  home.username = "nnonne";
  home.homeDirectory = "/home/nnonne";
  home.stateVersion = "26.05";
  home.sessionVariables.TERMCMD = "foot --class=file_chooser";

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

  programs.git = {
    enable = true;
    extraConfig = {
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
    automount = true; # Automatically mount new devices when plugged in
    notify = true; # Show notifications via your notification daemon (e.g., dunst, mako)
    tray = "never"; # Show tray icon only when a device is available (options: always, auto, never)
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
    astro-language-server
    typescript-language-server
    tailwindcss-language-server
    vscode-langservers-extracted # HTML/CSS/JSON/ESLint
    biome
    lua-language-server
    prettier
    prettierd
    eslint_d
    # jsonlint
    # markuplint
    # gradle-language-server
    groovy-language-server
    stylelint
    pyright
    ruff
    bash-language-server
    beautysh
    shellcheck
    dotenv-linter
    marksman
    markdownlint-cli2
    yaml-language-server
    yamllint
    nil
    nixfmt-rs
    # npm-groovy-lint
    tombi
    kulala-fmt

    kitty
    foot
    mpv
    fuzzel
    fnott
    mako
    wbg
    swaylock-effects

    libnotify
    wayfreeze
    grim
    slurp
    brightnessctl
    playerctl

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
    btop
    fastfetch
    pkgsUnstable.opencode
    impala

  ];
}
