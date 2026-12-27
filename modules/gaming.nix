{pkgs, ...}: {
  # -bin: build resmi, bisa submit skor dan multiplayer (osu-lazer build dari source tidak bisa).
  environment.systemPackages = [pkgs.osu-lazer-bin];
}
