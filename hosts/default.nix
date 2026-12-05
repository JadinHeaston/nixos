{ vars, ... }:

{
  networking.hostName = vars.hostname;

  time.timeZone = vars.timeZone;

  system.stateVersion = vars.systemStateVersion;

  nixpkgs.config.allowUnfree = vars.allowUnfree;
}
