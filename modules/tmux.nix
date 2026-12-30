{lib, pkgs, ...}: {
  # Overlay global (home-manager useGlobalPkgs=true), jadi pkgs.tmux di mana pun ikut 3.8a.
  nixpkgs.overlays = [
    (final: prev: let
      version = "3.8a";
    in {
      # Bump versi otomatis nonaktif begitu nixpkgs sudah >= 3.8a; patch di bawah tetap dipakai.
      # Kondisi di dalam nilai (bukan optionalAttrs): kalau di nama atribut -> infinite recursion.
      tmux = prev.tmux.overrideAttrs (old: let
        bump = lib.versionOlder prev.tmux.version version;
      in {
        version =
          if bump
          then version
          else old.version;
        src =
          if bump
          then
            prev.fetchFromGitHub {
              owner = "tmux";
              repo = "tmux";
              rev = version;
              hash = "sha256-mRgO/v2xjkkzmH5PjkQXJ3yjW4JzDM7ocHID/O/1cM8=";
            }
          else old.src;
        # Prompt di dalam pane (command-prompt -P) selalu di baris bawah, walau status-position
        # top. Tidak ada opsi untuk ini. --replace-fail: build gagal kalau source tmux berubah.
        postPatch =
          (old.postPatch or "")
          + ''
            substituteInPlace screen-redraw.c \
              --replace-fail 'wy = wp->yoff;' 'wy = wp->yoff + (int)wp->sy - 1;'
            substituteInPlace server-client.c \
              --replace-fail 'py = wp->yoff;' 'py = wp->yoff + wp->sy - 1;'
          '';
      });
    })
  ];

  # Bukan programs.tmux: modul itu menulis /etc/tmux.conf yang menimpa default tmux.
  environment.systemPackages =
    [pkgs.tmux]
    ++ (with pkgs.tmuxPlugins; [catppuccin vim-tmux-navigator resurrect continuum]);
  # dipanggil dari .config/tmux/tmux.conf
  environment.pathsToLink = ["/share/tmux-plugins"];
}
