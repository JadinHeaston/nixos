# NixOS Configuration

This is my Nix OS Configuration. Use at your own risk. :)

## NixOS 

Reload: `sudo nixos-rebuild switch --flake .#{HOST_ENTRY}`

Reload Plasma: `systemctl -M {USERNAME}@ --user restart plasma-plasmashell.service`

## Agenix

## Create/Edit Secret

> [!NOTE]
> This utilize the hosts private key. User specific files will require a valid user key as specified in [agenix-rules.nix](./secrets/agenix-rules.nix).

The `{SECRET_NAME}` should match the entry within the [agenix-rules.nix](./secrets/agenix-rules.nix).

```sh
AGENIX_RULES=./secrets/agenix-rules.nix nix run github:ryantm/agenix -- --identity /etc/ssh/agenix -e {SECRET_NAME}.age
```

### Initial Key Generation

### User

```sh
mkdir -p ~/.ssh

ssh-keygen -t ed25519 -f ~/.ssh/agenix -C "agenix-user-{USER}"

file ~/.ssh/agenix       # Private key
cat ~/.ssh/agenix.pub   # Public key
```

### Host

> [!NOTE]
> This should be done for each new host.


```sh
sudo ssh-keygen -t ed25519 -f /etc/ssh/agenix -N "" -C "agenix-host-{HOST_ID}"
```
