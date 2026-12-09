# Edit this configuration file to define what should be installed on your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, vars, ... }:

{
  # Agenix configuration
  imports = [
    ./modules/nixos/agenix.nix
  ];

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true; # CAN NOT BE USED WITH FLAKES

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Enable networking
  networking.hostName = vars.hostname;
  networking.wireless.enable = true;
  networking.networkmanager.enable = true;

  # Enabling bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true; # Powers on the adapter at boot
  };

  # Set your time zone.
  time.timeZone = vars.timeZone;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Attempting to fix audio popping
  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=0
  '';

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.${vars.username} = {
    isNormalUser = true;
    description = vars.fullName;
    extraGroups = [ "networkmanager" "wheel" ];
  
    packages = with pkgs; [
      thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = vars.allowUnfree;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [ 
    btop
    htop

    git
    lazygit

    keepassxc

    ncdu
    neovim
    steam
    vlc
  ];

  # Ensure the default editor is installed for root
  users.users.root.packages = [ pkgs.neovim ];

  # Setting root default editor. Runs for interactive shells (like `sudo su`)
  environment.interactiveShellInit = ''
    if [ "$(id -u)" -eq 0 ]; then
      export EDITOR="nvim"
      export VISUAL="nvim"
    fi
  '';

  services.libinput = {
    enable = true;
    touchpad = {
      naturalScrolling = true;
    };
  };

  # KeeDav Configuration
  services.davfs2 = {
    enable = true;
    settings.globalSection.ask_auth = false;
  };
  
  systemd.services.webdav-mount = {
    description = "Mount KeeDav (KeePass WebDAV)";
  
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
  
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
  
      ExecStart = pkgs.writeShellScript "mount-keedav" ''
        set -euo pipefail
  
        mkdir -p /mnt/keedav
  
        uid="$(${pkgs.coreutils}/bin/id -u ${vars.username})"
        gid="$(${pkgs.coreutils}/bin/id -g ${vars.username})"
  
        url="$(${pkgs.gawk}/bin/awk 'NR == 1 { print $1 }' /etc/davfs2/secrets)"
  
        ${pkgs.davfs2}/bin/mount.davfs \
          -o "uid=$uid,gid=$gid,file_mode=0660,dir_mode=0770" \
          "$url" \
          /mnt/keedav
      '';
  
      ExecStop = "${pkgs.util-linux}/bin/umount /mnt/keedav";
    };
  };
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
}
