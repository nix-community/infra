{ config, ... }:
{
  sops.secrets.temp-cache-key = { };

  services.harmonia.cache = {
    enable = true;
    signKeyPaths = [ config.sops.secrets.temp-cache-key.path ];
    settings.priority = 50; # prefer c.n.o
  };

  services.harmonia.daemon.enable = true;

  services.nginx.virtualHosts."temp-cache.nix-community.org" = {
    locations."/" = {
      proxyPass = "http://127.0.0.1:5000";
      extraConfig = ''
        proxy_redirect http:// https://;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
      '';
    };
  };
}
