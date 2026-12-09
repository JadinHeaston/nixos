# NixOS Configuration

This is my Nix OS Configuration. Use at your own risk. :)

## Common Commands

### NixOS

Reload: `sudo nixos-rebuild switch --flake .#{HOST_ID}`

### Plasma

Reload Plasma: `systemctl -M {USER}@ --user restart plasma-plasmashell.service`

## Agenix

## Create/Edit Secret

> [!NOTE]
> This utilize the hosts private key. User specific files will require a valid user key as specified in [agenix-rules.nix](./secrets/agenix-rules.nix).

The `{SECRET_NAME}` should match the entry within the [agenix-rules.nix](./secrets/agenix-rules.nix).

```sh
AGENIX_RULES=./secrets/agenix-rules.nix nix run github:ryantm/agenix -- --identity /etc/ssh/agenix -e {SECRET_NAME}.age
```

### Initial Key Generation

#### Initial Key Generation - User

```sh
mkdir -p ~/.ssh

ssh-keygen -t ed25519 -f ~/.ssh/agenix -C "agenix-user-{USER}"

file ~/.ssh/agenix       # Private key
cat ~/.ssh/agenix.pub   # Public key
```

#### Initial Key Generation - Host

> [!NOTE]
> This should be done for each new host.


```sh
sudo ssh-keygen -t ed25519 -f /etc/ssh/agenix -N "" -C "agenix-host-{HOST_ID}"
```

## Adding a New Host

### Preperation Steps (on current active host)

1. Configure a new [host](./hosts) profile (minus the hardware configuration).
2. [Generate an agenix host key](#initial-key-generation---host).
  - Ensure you don't overwrite the current host key.
  - This key will need manually moved to the new host.
3. Add it to the [agenix-rules](secrets/agenix-rules.nix).
4. Prepare to move both the new host key and existing user key to the new host.
  - This is best done by placing it on the installer USB.

### Installing (on new host)

1. Update permissions for ease-of-use: `sudo chown -R {USER_NAME}:root /etc/nixos`
2. Copy the hardware-configuration to a safe temporary location: `cp /etc/nixos/hardware-configuration.nix ~/`
3. Clear the /etc/nixos directory: `rm /etc/nixos/*`
3. Use Git to clone this repository.
  - Install Git temporarily: `nix shell nixpkgs#git --extra-experimental-features nix-command --extra-experimental-features flakes`
  - Clone this repository: `git clone https://github.com/JadinHeaston/nixos.git /etc/nixos/`
    - We utilize HTTPS here because we are unauthenticated, but the repository is public.
4. Copy the hardware-configuration from earlier to the new host profile directory: `cp ~/hardware-configuration.nix /etc/nixos/hosts/{HOST_ID}/`
  - You can clear out the temporary home directory hardware-configuration at this point. Safer to keep it for a bit though. - `rm ~/hardware-configuration.nix`
5. Stage the new hardware-configuration file so agenix and nix can see it properly. `git add /etc/nixos/hosts/{HOST_ID}/hardware-configuration.nix`
6. Move the user and host keys prepared during the [Preperation Steps](#preperation-steps-on-current-active-host] (often on the installation USB).
  - User Location: `~/.ssh/agenix`
  - Host Location: `/etc/ssh/agenix`
6. Apply the configuration: `sudo nixos-rebuild switch --flake .#{HOST_ID}`
7. The system should be set up!
  - UI changes may require a reboot.
8. Update the git remote (origin) URL: `git remote remove origin && git remote add origin git@github.com:JadinHeaston/nixos.git`
  - New repo interactions will require the primary GitHub SSH key from KeePass.

