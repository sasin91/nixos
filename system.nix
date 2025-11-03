{ config, pkgs, ... }:

{
  imports = [ ./secure-boot.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

  networking.hostName = "darkstar";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Copenhagen";
  i18n.defaultLocale = "en_DK.UTF-8";

  console.font = "Lat2-Terminus16";
  console.keyMap = "dk";

  users.users.lotd = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" "networkmanager" "pipewire" ];
    home = "/home/lotd";
  };

  fileSystems."/" = { device = "/dev/nvme0n1p5"; fsType = "ext4"; };
  fileSystems."/boot/efi" = { device = "/dev/nvme0n1p1"; fsType = "vfat"; };
  fileSystems."/home/lotd/Projects" = { device = "UUID=905c1f93-4705-478c-ba7e-05a8c9ad3f15"; fsType = "xfs"; };

  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
    neovim git curl wget gcc llvm php symfony-cli
    nodejs_20 bun docker docker-compose mariadb postgresql sqlite
    s3cmd timeshift slack steam firefox

    phpPackages.composer

    # PHP buildEnv with xdebug
    (pkgs.php.buildEnv {
      extensions = ({ enabled, all }: enabled ++ (with all; [
        xdebug
      ]));
      extraConfig = ''
        xdebug.mode=debug,profile
        memory_limit = 2G
      '';
    })
  ]; 

  services.phpfpm.phpOptions = ''
    display_errors = on;
  '';

  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      dns = [ "1.1.1.1" ];
      log-driver = "journald";
      storage-driver = "overlay2";
    };
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  services.postgresql = {
    enable = true;
    ensureDatabases = [ "juice" "sasin91" ];
    enableTCPIP = true;
    authentication = pkgs.lib.mkOverride 10 ''
      local all      all     trust
      host  all      all     127.0.0.1/32   trust
      host  all      all     ::1/128        trust
   '';
    initialScript = pkgs.writeText "backend-initScript" ''
      CREATE ROLE juice WITH LOGIN PASSWORD 'ChangeMe!' CREATEDB;
      CREATE DATABASE juice;
      GRANT ALL PRIVILEGES ON DATABASE juice TO juice;
    '';
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    systemWide = true;
    alsa.enable = false;
    alsa.support32Bit = false;
    pulse.enable = true;
    jack.enable = true;
  };

  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;

  services.xserver = {
    enable = true;
    windowManager.dwm.enable = true;
    desktopManager.xfce.enable = true;
    displayManager.lightdm.enable = true;
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc.automatic = true;
  nix.gc.dates = "weekly";

  system.stateVersion = "25.05";
}
