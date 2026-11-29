{
  description = "NixOS configuration of our builders";

  nixConfig.extra-substituters = [
    "https://nix-community.cachix.org"
    "https://temp-cache.nix-community.org"
  ];
  nixConfig.extra-trusted-public-keys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    "temp-cache.nix-community.org-1:RSXIfGjilfBsilDvj03/VnL/9qAxacBnb1YQvSdCoDc="
  ];

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; } // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      imports = [
        ./dev/dnscontrol.nix
        ./dev/docs.nix
        ./dev/effect-deploy.nix
        ./dev/effect-pages.nix
        ./dev/effect-repo-list.nix
        ./dev/effect-update-lock.nix
        ./dev/sops.nix
        ./dev/terraform.nix
        ./modules
        inputs.hercules-ci-effects.flakeModule
        inputs.lite-config.flakeModule
        inputs.treefmt-nix.flakeModule
      ];

      lite-config =
        { lib, ... }:
        {
          nixpkgs = {
            overlays = [
              (final: prev: (import ./dev/packages.nix { inherit final prev inputs; }))
            ];
          };

          hostModuleDir = "${self}/hosts";

          hosts = {
            build01.system = "x86_64-linux";
            build03.system = "x86_64-linux";
            build04.system = "aarch64-linux";
            build05.system = "aarch64-linux";
            darwin01.system = "aarch64-darwin";
            darwin02.system = "aarch64-darwin";
            web01.system = "x86_64-linux";
          };

          systemModules = [
            (
              { hostPlatform, ... }:
              {
                imports =
                  lib.optionals hostPlatform.isDarwin [ ./modules/darwin/common ]
                  ++ lib.optionals hostPlatform.isLinux [ ./modules/nixos/common ];
              }
            )
          ];
        };

      perSystem =
        {
          lib,
          pkgs,
          self',
          system,
          ...
        }:
        {
          imports = [
            ./dev/shell.nix
          ];
          treefmt = {
            flakeCheck = system == "x86_64-linux";
            imports = [ ./dev/treefmt.nix ];
          };

          apps.nixos-anywhere = {
            type = "app";
            program = lib.getExe pkgs.nixos-anywhere;
          };

          checks = {
            inherit (self') formatter;
            inherit (pkgs.hydraPackages) hydra-rust-tests;
          }
          // lib.mapAttrs' (n: lib.nameValuePair "devShell-${n}") self'.devShells
          //
            lib.mapAttrs' (name: config: lib.nameValuePair "host-${name}" config.config.system.build.toplevel)
              (
                (lib.filterAttrs (_: config: config.pkgs.stdenv.hostPlatform.system == system)) (
                  self.darwinConfigurations // self.nixosConfigurations
                )
              )
          //
            lib.mapAttrs' (name: config: lib.nameValuePair "host-${name}" config.config.system.build.toplevel)
              (
                (lib.filterAttrs (_: config: config.pkgs.stdenv.buildPlatform.system == system))
                  self.nixbsdConfigurations
              )
          // pkgs.lib.optionalAttrs (system == "aarch64-linux" || system == "x86_64-linux") {
            nixosTests-kernel-clang-lto = pkgs.callPackage ./dev/kernel-test.nix { inherit inputs; };
          }
          // pkgs.lib.optionalAttrs (system == "x86_64-linux") (
            let
              inherit (pkgs.nixosTests.victoriametrics)
                external-promscrape-config
                vmalert
                ;
            in
            {
              inherit (self'.packages)
                dnscontrol-check
                docs
                docs-linkcheck
                sops-check
                terraform-validate
                ;
              inherit (pkgs.hydraPackages) hydra-tests;
              nixbot-tests = inputs.nixbot.packages.${system}.nixbot.tests.pytest;
              nixbot-effects-tests = inputs.nixbot.packages.${system}.nixbot-effects.tests.pytest;
              outpaths = pkgs.writeText "outpaths.json" (
                builtins.toJSON (
                  builtins.mapAttrs (
                    _: n: builtins.unsafeDiscardStringContext n.config.system.build.toplevel
                  ) self.nixosConfigurations
                )
              );
            }
            // lib.mapAttrs' (name: value: lib.nameValuePair "nixosTests-${name}" value) {
              inherit (pkgs.nixosTests)
                harmonia
                ;
              inherit (inputs.nixbot.checks.${system}) nixbot;
              grafana = pkgs.nixosTests.grafana.provision;
              hydra-install = import "${inputs.hydra}/nixos-tests/install.nix" { inherit pkgs; };
              hydra-limits = import "${inputs.hydra}/nixos-tests/limits.nix" { inherit pkgs; };
              hydra-transient-retry = import "${inputs.hydra}/nixos-tests/transient-retry.nix" { inherit pkgs; };
              victoriametrics-external-promscrape-config = external-promscrape-config;
              victoriametrics-vmalert = vmalert;
            }
          );
        };

      flake.nixbsdConfigurations =
        let
          inherit (inputs.nixbsd.lib) nixbsdSystem;
          common = [ ./hosts/freebsd/build.nix ];
          specialArgs = { inherit inputs; };
        in
        {
          build01-freebsd = nixbsdSystem {
            inherit specialArgs;
            modules = common ++ [
              {
                virtualisation.vmVariant.virtualisation.cores = 12; # 1/2
                virtualisation.vmVariant.virtualisation.memorySize = 64 * 1024; # 1/2
              }
            ];
          };
          build03-freebsd = nixbsdSystem {
            inherit specialArgs;
            modules = common ++ [
              {
                virtualisation.vmVariant.virtualisation.cores = 48; # 1/2
                virtualisation.vmVariant.virtualisation.memorySize = 128 * 1024; # 1/2
              }
            ];
          };
          freebsd-netboot = nixbsdSystem {
            inherit specialArgs;
            modules = [ ./hosts/freebsd/netboot.nix ];
          };
        };
    };
}
