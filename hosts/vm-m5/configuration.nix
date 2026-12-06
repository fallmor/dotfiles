{
  pkgs,
  hello-go,
  username,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/stylix.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "vm-m5";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "fr_FR.UTF-8";
  console.keyMap = "fr";
  services.xserver.xkb = {
    layout = "fr";
    variant = "mac";
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "Mor Fall";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIdqioCiqakUGpCc3jLBmltOBIyCKzSQg1+Ncxp4Brkp mor@air-de-mor"
    ];
  };

  programs.zsh.enable = true;

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # UTM : presse-papier et résolution
  services.spice-vdagentd.enable = true;
  services.qemuGuest.enable = true;

  services.openssh.enable = true;

  zramSwap.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = [
    pkgs.git
    # hello-go n'exporte que x86_64-linux
    (pkgs.buildGoModule {
      pname = "hello";
      version = "0.1.0";
      src = hello-go;
      vendorHash = null;
    })
  ];

  system.stateVersion = "26.11";
}
