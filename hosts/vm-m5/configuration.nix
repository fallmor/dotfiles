{
  pkgs,
  hello-go,
  username,
  ...
}:
{
  imports = [
    ./disko.nix
    ../../modules/nix-gc.nix
    ../../modules/stylix.nix
  ];

  hardware.facter.reportPath = ./facter.json;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Étend la racine quand le disque est agrandi dans UTM
  boot.growPartition = true;
  fileSystems."/".autoResize = true;

  # Applique la branche master dès qu'elle change
  services.comin = {
    enable = true;
    remotes = [
      {
        name = "origin";
        url = "https://github.com/fallmor/dotfiles.git";
        branches.main.name = "master";
      }
    ];
  };

  networking.hostName = "vm-m5";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "fr_FR.UTF-8";
  console.keyMap = "fr";
  users.users.${username} = {
    isNormalUser = true;
    description = "Mor Fall";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.zsh;
    linger = true;
    openssh.authorizedKeys.keys = import ../../modules/ssh-keys.nix;
  };

  programs.zsh.enable = true;

  # i3 est lancé par home-manager (home/i3.nix)
  services.xserver = {
    enable = true;
    xkb = {
      layout = "fr";
      variant = "mac";
    };
    displayManager.lightdm.enable = true;
    desktopManager.session = [
      {
        name = "home-manager";
        start = ''
          ${pkgs.runtimeShell} $HOME/.hm-xsession &
          waitPID=$!
        '';
      }
    ];
  };
  services.displayManager.defaultSession = "home-manager";
  programs.dconf.enable = true;

  stylix.image = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/AngelJumbo/gruvbox-wallpapers/a403bfce623a28ee3c2ead4e33f2f747a6bdaedc/wallpapers/minimalistic/great-wave-of-kanagawa-gruvbox.png";
    hash = "sha256-ZQtVxVTXIlTi6Pv7XKy+nFczBa5dduDRc4rLRlPbzbw=";
  };
  stylix.imageScalingMode = "fill";
  home-manager.users.${username} =
    { lib, ... }:
    {
      imports = [ ../../home/i3.nix ];
      # Serveur Rex joignable depuis le Mac : ssh://morfall@vm-m5
      services.rex.enable = true;
      home.packages = [ pkgs.pgcli ];
      # Pas de trousseau dans la VM
      xdg.configFile."pgcli/config".text = ''
        [main]
        keyring = False
      '';
      # Les changements de contexte vont dans le premier fichier
      home.sessionVariables.KUBECONFIG = lib.mkForce "$HOME/.kube/config:/etc/rancher/k3s/k3s.yaml";
    };

  services.k3s = {
    enable = true;
    extraFlags = [ "--write-kubeconfig-mode=0644" ];
  };
  networking.firewall = {
    allowedTCPPorts = [ 6443 ];
    trustedInterfaces = [ "cni0" ];
  };

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    settings = {
      timezone = "Europe/Paris";
      log_timezone = "Europe/Paris";
      shared_preload_libraries = "pg_stat_statements";
      track_io_timing = true;
    };
    ensureDatabases = [ username ];
    ensureUsers = [
      {
        name = username;
        ensureDBOwnership = true;
        ensureClauses.superuser = true;
      }
    ];
  };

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
