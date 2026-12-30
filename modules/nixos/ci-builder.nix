{ inputs, ... }:
{
  disabledModules = [
    "services/continuous-integration/hydra/builder.nix"
    "services/continuous-integration/hydra/default.nix"
  ];

  imports = [
    ../shared/ci-builder.nix
    (import "${inputs.hydra}/nixos-modules/builder-module.nix")
  ];

  nixCommunity.hydra.instances = {
    standard = {
      buildCores = 4;
      maxJobs = 16;
    };
    big-parallel = {
      buildCores = 30;
      maxJobs = 1;
      supportedFeatures = [ "big-parallel" ];
    };
    nixos-test = {
      buildCores = 4;
      maxJobs = 4;
      supportedFeatures = [
        "kvm"
        "nixos-test"
        "uid-range"
      ];
    };
  };
}
