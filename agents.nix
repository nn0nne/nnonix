{pkgs, ...}: {
  # Tooling untuk agent coding (claude-code dipasang di configuration.nix,
  # pi lewat Home Manager di pi.nix).
  environment.systemPackages = [
    (pkgs.callPackage ./caveman.nix {})  ];

  # Matikan telemetri caveman (default-nya menyala). Standar DO_NOT_TRACK.
  environment.variables.DO_NOT_TRACK = "1";

  # Binary cache pi.nix, supaya pi tidak di-compile dari source.
  nix.settings = {
    extra-substituters = ["https://pi.cachix.org"];
    extra-trusted-public-keys = [
      "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
    ];
  };
}
