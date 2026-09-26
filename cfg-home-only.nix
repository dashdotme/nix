{ config, ...}:

{

  nix.settings.download-buffer-size = 4294967296; # 4 GB; to speed up flake bumps

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    nvidiaSettings = true;
    open = false;
  };

  boot.kernelParams = [
    "nvidia-drm.modeset=1"
    "processor.max_cstate=1"
    "intel_idle.max_cstate=1"
  ];

  systemd.services.systemd-suspend.environment.SYSTEMD_SLEEP_FREEZE_USER_SESSIONS = "false";

  systemd.services."systemd-suspend" = {
    serviceConfig = {
      Environment=''"SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=false"'';
    };
  };

  networking.hostName = "home_desktop";

  users.users.dash.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICT/5AS1je9Z9CSVjnhW9X/NurPDRKQI6nJTAj7UMBHo framework"
  ];

  # self-hosted GitHub Actions runners (`runs-on: kinbots`) for kindeavours
  services.arcRunners = {
    enable = true;
    githubConfigUrl = "https://github.com/dashdotme/kindeavours";
    scaleSetName = "kinbots";
    maxRunners = 2;
    githubTokenFile = "/var/lib/secrets/kinbots/github-token";
    # / is nearly full; dedicated partition, see mounts-home.nix
    storageDir = "/mnt/kinbots";
    cache.maxSizeGB = 20;
  };

}
