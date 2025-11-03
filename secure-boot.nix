{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [ mokutil sbsigntool ];

  # Auto-sign NixOS kernels using systemd service
  systemd.services.autoSignKernel = {
    description = "Auto-sign NixOS kernels for Secure Boot";
    after = [ "local-fs.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "/etc/secure-boot/sign-kernels.sh";
    };
  };
}
