{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.nixCommunity.hydra;

  supported = lib.unique (
    lib.concatMap (instance: instance.supportedFeatures or [ ]) (lib.attrValues cfg.instances)
  );

  features = lib.mapAttrs (
    _: settings:
    settings
    // {
      supportedFeatures = lib.subtractLists (lib.subtractLists (settings.supportedFeatures or [ ]
      ) supported) config.nix.settings.system-features;
    }
  ) cfg.instances;
in
{
  options.nixCommunity.hydra.instances = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };
  config = {
    assertions = [
      {
        assertion = config.nix.package.version == pkgs.hydraPackages.hydra.nix.version;
        message = "keep nix versions in sync";
      }
    ];

    nix.package = pkgs.nixVersions.nix_2_36;

    nix.settings.cores = config.nix.settings.max-jobs / 4;

    # match nixbot timeouts
    # https://github.com/Mic92/nixbot/blob/6764a0ef1c704b6db339f19d81cb5642a2508dff/nixosModules/nixbot.nix#L264

    # causes problems with cgroups: https://github.com/nix-community/infra/issues/1459#issuecomment-2507146996
    nix.settings.max-silent-time = toString (60 * 20 * 3); # 3x nixbot

    nix.settings.timeout = toString (60 * 60 * 3);

    services.hydra-queue-builder-dev.instances = lib.mapAttrs (name: settings: {
      inherit settings;
      queueRunnerAddr = "https://queue-runner.hydra.nix-community.org";
      authorizationFile = config.sops.secrets."hydra-queue-builder-${name}".path;
    }) features;

    sops.secrets = lib.mapAttrs' (name: _: {
      name = "hydra-queue-builder-${name}";
      value = {
        key = "hydra-queue-builder-token-${config.networking.hostName}-${name}";
        owner = "hydra-queue-builder";
        sopsFile = "${inputs.self}/modules/secrets/hydra-queue-builder.yaml";
      };
    }) cfg.instances;
  };
}
