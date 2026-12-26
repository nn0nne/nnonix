{lib, pkgs, ...}: {
  # Overlay global (home-manager useGlobalPkgs=true), jadi pkgs.tmux di mana pun ikut 3.8a.
  nixpkgs.overlays = [
    (final: prev: let
      version = "3.8a";
    in {
      # Otomatis nonaktif begitu nixpkgs sudah >= 3.8a; lalu hapus file ini.
      # Kondisi di dalam nilai (bukan optionalAttrs): kalau di nama atribut -> infinite recursion.
      tmux =
        if lib.versionOlder prev.tmux.version version
        then
          prev.tmux.overrideAttrs (_: {
            inherit version;
            src = prev.fetchFromGitHub {
              owner = "tmux";
              repo = "tmux";
              rev = version;
              hash = "sha256-mRgO/v2xjkkzmH5PjkQXJ3yjW4JzDM7ocHID/O/1cM8=";
            };
          })
        else prev.tmux;
    })
  ];

  # Bukan programs.tmux: modul itu menulis /etc/tmux.conf yang menimpa default tmux.
  environment.systemPackages =
    [pkgs.tmux]
    ++ (with pkgs.tmuxPlugins; [catppuccin cpu vim-tmux-navigator resurrect continuum]);
  # dipanggil dari .config/tmux/tmux.conf
  environment.pathsToLink = ["/share/tmux-plugins"];
}
