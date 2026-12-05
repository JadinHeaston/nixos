let
  # Users
  user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFNzk2lBYlmk7Ykd9NCF9/W6Dz4Ow6DZqVa6iGwPsocl agenix-user-jadin";

  # Hosts
  jadin-lt = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIANX5CjBiTjTaseYjjCumAfEYyjV+0mBt4SvJnJ+CKA1 agenix-host-jadin_lt";

in
{
  # Shared secrets
  "keedav.age".publicKeys = [
    user
    jadin-lt
  ];

  # Personal-only secrets
  "github-token.age".publicKeys = [
    user
  ];

  # Machine-only secrets
  "jadin-lt-backup-key.age".publicKeys = [
    jadin-lt
  ];
}
