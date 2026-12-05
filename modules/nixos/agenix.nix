{ ... }:

{
  age.identityPaths = [
    "/etc/ssh/ssh_host_ed25519_key"
  ];

  age.secrets.keedav = {
    file = ../../secrets/keedav.age;
    owner = "root";
    group = "root";
    mode = "0400";
  };
}
