{
  inputs,
  pkgs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;

  # shortcut: hash installer osu!install.exe di nix-gaming kedaluwarsa (ppy mengganti file);
  # hapus blok ini dan pakai gaming.osu-stable lagi setelah upstream memperbarui info.json.
  gaming = inputs.nix-gaming.packages.${system};
  osuStableSrc = pkgs.runCommand "osu-stable-pkg" {} ''
    cp -r ${inputs.nix-gaming}/pkgs/osu-stable $out
    chmod -R u+w $out
    echo '{"hash":"sha256-ja3NsJC7d9jaUzBR4BBVrPX9fr7PTDubXvvTLQ6zi4o="}' > $out/info.json
  '';
  osuStable = pkgs.callPackage osuStableSrc {
    inherit (gaming) osu-mime proton-osu-bin umu-launcher-git;
    wine = gaming.wine-osu;
    wine-discord-ipc-bridge = gaming.wine-discord-ipc-bridge.override {wine = gaming.wine-osu;};
  };
in {
  environment.systemPackages = [osuStable];

  programs.steam.platformOptimizations.enable = true;
  programs.gamemode.enable = true; # osu-stable memanggil gamemode lewat D-Bus
}
