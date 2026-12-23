# https://github.com/NixOS/hydra/blob/?/nixos-modules/builder-module.nix
{
  config,
  inputs,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.hydra-queue-builder-dev;
  hydraPrograms = pkgs.callPackage "${inputs.hydra}/packaging/programs.nix" {
    nix = config.nix.package;
  };
  user = "hydra-queue-builder";

  format = pkgs.formats.toml { };

  common = import "${inputs.hydra}/nixos-modules/builder-options.nix" { inherit lib config; };

  suffix = name: lib.optionalString (name != "default") "-${name}";
  configPath = name: "hydra/builder${suffix name}.toml";

  # `enable` keeps the original service. Each entry in `instances` adds one more.
  instances = lib.optionalAttrs cfg.enable { default = cfg; } // cfg.instances;

  mkService = name: icfg: {
    description = "Hydra Queue Builder main service${
      lib.optionalString (name != "default") " (${name})"
    }";
    startType = "foreground";
    dependencies = [ "NETWORKING" ];
    inherit user;
    environment = { } // hydraPrograms.envFor { } hydraPrograms.programs.hydra-builder;
    path = [ config.nix.package ];

    restart = true;

    preStart = "sleep 10";

    startCommand = [
      "${icfg.package}/bin/hydra-builder"
      "--gateway-endpoint"
      icfg.queueRunnerAddr
      "--config-path"
      "/etc/${configPath name}"
    ]
    ++ lib.optionals (icfg.authorizationFile != null) [
      "--authorization-file"
      icfg.authorizationFile
    ];
  };
in
{
  options = {
    services.hydra-queue-builder-dev = common.connectionOptions // {
      enable = lib.mkEnableOption "QueueBuilder";

      settings = common.settingsOption;

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.hydraPackages.hydra-builder;
        defaultText = lib.literalExpression "pkgs.hydraPackages.hydra-builder";
      };

      instances = lib.mkOption {
        description = common.instancesDescription;
        default = { };
        type = lib.types.attrsOf (lib.types.submodule common.instanceModule);
      };
    };
  };

  config = lib.mkIf (instances != { }) {
    assertions = [
      {
        assertion = !(cfg.instances ? default);
        message = "services.hydra-queue-builder-dev.instances.default is reserved for the top-level builder.";
      }
    ];

    init.services = lib.mapAttrs' (
      name: icfg: lib.nameValuePair "hydra-queue-builder-dev${suffix name}" (mkService name icfg)
    ) instances;

    environment.etc = lib.mapAttrs' (
      name: icfg:
      lib.nameValuePair (configPath name) {
        source = format.generate "builder${suffix name}.toml" (
          lib.filterAttrsRecursive (_: v: v != null) icfg.settings
        );
      }
    ) instances;

    systemd.tmpfiles.rules = [
      "d /nix/var/nix/gcroots/per-user/${user} 0755 ${user} hydra -"
    ];

    nix = {
      settings = {
        extra-trusted-users = [ user ];
        extra-experimental-features = [ "nix-command" ];
      };
    };

    users = {
      groups.hydra = { };
      users.${user} = {
        group = "hydra";
        home = "/var/lib/hydra-queue-builder";
        isSystemUser = true;
      };
    };
  };
}
