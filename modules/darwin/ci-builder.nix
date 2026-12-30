{ inputs, ... }:
{
  imports = [
    ../shared/ci-builder.nix
    (import "${inputs.hydra}/darwin-modules/builder-module.nix")
  ];

  nixCommunity.hydra.instances = {
    standard = {
      buildCores = 2;
      maxJobs = 10;
    };
    big-parallel = {
      buildCores = 5;
      maxJobs = 1;
      supportedFeatures = [ "big-parallel" ];
    };
  };

  users = {
    users.hydra-queue-builder.uid = 6535;
    groups.hydra.gid = 6535;
  };
}
