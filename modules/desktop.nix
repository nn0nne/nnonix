{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.mangowm.nixosModules.mango];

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

  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-wlr];
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    lowLatency.enable = true;
  };
  security.rtkit.enable = true;

  services.libinput.enable = true;
  services.gvfs.enable = true;
  services.xserver.desktopManager.runXdgAutostartIfNone = true;
  security.polkit.enable = true;
  security.pam.services.swaylock = {};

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

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
      }
    ];
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [fcitx5-mozc];
    fcitx5.waylandFrontend = true;
  };
}
