{
  imports = [
    ./hardware-configuration.nix
    ./modules/system.nix
    ./modules/network.nix
    ./modules/samba.nix
    ./modules/power.nix
    ./modules/nvidia.nix
    ./modules/desktop.nix
    ./modules/gaming.nix
    ./modules/packages.nix
    ./modules/agents.nix
    ./modules/tmux.nix
  ];

  system.stateVersion = "26.11";
}
