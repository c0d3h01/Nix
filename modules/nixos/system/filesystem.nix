{
  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nix-root";
      fsType = "btrfs";
      options = ["subvol=@"];
    };

    "/nix" = {
      device = "/dev/disk/by-label/nix-root";
      fsType = "btrfs";
      options = ["subvol=@nix"];
    };

    "/var" = {
      device = "/dev/disk/by-label/nix-root";
      fsType = "btrfs";
      options = ["subvol=@var"];
    };

    "/boot" = {
      device = "/dev/disk/by-label/NIX-BOOT";
      fsType = "vfat";
      options = ["fmask=0077" "dmask=0077"];
    };

    "/home" = {
      device = "/dev/disk/by-label/nix-root";
      fsType = "btrfs";
      options = ["subvol=@home"];
    };
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 8192;
    }
  ];
}
