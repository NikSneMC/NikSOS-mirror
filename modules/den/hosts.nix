let
  operator.sshKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINFbx1Sj500TEX8qbw5cFIG9nP8uLeBJGUHpDwMSosMP niksne@konran"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINdhtDO3Z1MrC/uICq7qSW6yMPfPW5WgvavrFHXIUpcP niksne@nakama"
  ];
in {
  x86_64-linux = {
    nakama = {
      users.niksne = operator;

      role = "workstation";
      hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHxsrqXzsiLa0mlMD1t0YggugeSKBh3FrU7D1+31na1H root@nakama";
    };

    konran = {
      users.niksne = operator;

      role = "workstation";
      hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEILLXHAl97POqvAb0LE6ZVH39lALHVcTdk+MB3BYNde root@konran";

      builder = {
        enable = true;
        clients = ["nakama"];
        maxJobs = 36;
        speedFactor = 36;
        systems = [
          "x86_64-linux"
          "i686-linux"
          "aarch64-linux"
        ];
        supportedFeatures = [
          "benchmark"
          "nixos-test"
          "kvm"
          "recursive-nix"
          "big-parallel"
        ];
      };
    };

    kuroko = {
      users.niksne = operator;
      hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIObpLNjQvtA4k+ud/By+KJV1Q0Lkbv/R6Id7m0NmDu6W root@kuroko";
    };

    kounai = {
      users.niksne = operator;
      hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKSD1OZNyQV+gPNyD/ZX+da1W/HqQ8ucfXH2pdintCsE root@kounai";
      role = "gateway";
    };

    kougai = {
      users.niksne = operator;
      hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL7GIT/nRN2GtbPaywHxCQR3oelASx8Q4SidCyf1I60V root@kougai";
      role = "gateway";
    };

    mukuchi.role = "live-iso";

    oshaberi.role = "live-iso";
  };
}
