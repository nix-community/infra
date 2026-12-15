{
  config,
  lib,
  pkgs,
  ...
}:
let
  # need withPAM so it works with the default macOS sshd config
  package = pkgs.openssh.override { withPAM = true; };
in
{
  environment.systemPackages = [ package ];

  # managed manually
  services.openssh.enable = null;

  services.openssh.prependConfig = ''
    UsePAM no
  '';

  launchd.daemons.nix-sshd = {
    script = "${lib.getExe' package "sshd"} -D -e -f /etc/ssh/sshd_config -p 22";
    environment = {
      inherit (config.environment.variables) NIX_SSL_CERT_FILE;
    };
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = true;

      StandardErrorPath = "/var/log/nix-sshd.log";
      StandardOutPath = "/var/log/nix-sshd.log";
    };
  };
}
