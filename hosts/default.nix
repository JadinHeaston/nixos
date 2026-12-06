{ vars, ... }:

{
  networking.hostName = vars.hostname;

  time.timeZone = vars.timeZone;

  system.stateVersion = vars.systemStateVersion; # This option defines the first version of NixOS you have installed on this particular machine. Do NOT change on upgrades.

  nixpkgs.config.allowUnfree = vars.allowUnfree;
}
