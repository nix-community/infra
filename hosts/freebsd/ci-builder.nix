{
  config,
  inputs,
  pkgs,
  ...
}:
{
  nixpkgs.overlays = [
    (final: _: {
      hydraPackages = import ../../dev/hydra-packages.nix {
        inherit final inputs;
      };
    })
  ];

  assertions = [
    {
      assertion = config.nix.package.version == pkgs.hydraPackages.hydra.nix.version;
      message = "keep nix versions in sync";
    }
  ];

  nix.package = pkgs.nixVersions.nix_2_36;

  services.hydra-queue-builder-dev = {
    enable = true;
    authorizationFile = "/mnt/secrets/freebsd-queue-builder-token";
    queueRunnerAddr = "https://queue-runner.hydra.nix-community.org";
    settings = {
      buildCores = 4;
    };
  };

  init.services.hydra-queue-builder-dev = {
    requiredFiles = [ config.services.hydra-queue-builder-dev.authorizationFile ];
  };
}
