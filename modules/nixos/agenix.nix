{ ... }:

{
  age.identityPaths = [
    "/etc/ssh/agenix"
  ];

  age.secrets.keedav = {
    file = ../../secrets/keedav.age;
    path = "/etc/davfs2/secrets";
    owner = "root";
    group = "root";
    mode = "0400";
  };
}
