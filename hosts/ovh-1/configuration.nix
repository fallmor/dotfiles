{
  modulesPath,
  pkgs,
  username,
  ...
}:
{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
    ./disko.nix
    ./frenchio.nix
    ./healthcheck.nix
    ../../modules/nix-gc.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  boot.loader.grub = {
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  networking.hostName = "ovh-1";
  time.timeZone = "Europe/Paris";

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = import ../../modules/ssh-keys.nix;
  };
  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
  services.fail2ban.enable = true;

  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "@wheel" ];
  };

  zramSwap.enable = true;

  environment.systemPackages = with pkgs; [
    git
    htop
  ];

  system.stateVersion = "26.11";
}
