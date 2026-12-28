let
  excludes = [
    ".tack/default.nix"
  ];
in
{
  perSystem =
    { pkgs, system, ... }:
    {
      treefmt = {
        flakeCheck = system == "x86_64-linux";
        # Used to find the project root
        projectRootFile = ".git/config";

        programs = {
          deadnix.enable = true;
          dnscontrol.enable = true;
          keep-sorted.enable = true;
          nixf-diagnose.enable = true;
          nixfmt.enable = true;
          ruff-check.enable = true;
          ruff-format.enable = true;
          rumdl-format.enable = true;
          shellcheck.enable = true;
          statix.enable = true;
          terraform.enable = true;
          tombi.enable = true;
        };

        programs.shfmt = {
          enable = true;
          indent_size = 2;
          simplify = true;
        };

        programs.yamlfmt = {
          enable = true;
          settings.formatter.retain_line_breaks_single = true;
          excludes = [
            "*secrets.yaml"
            "modules/secrets/*.yaml"
          ];
        };

        settings.formatter = {
          editorconfig-checker = {
            command = pkgs.editorconfig-checker;
            includes = [ "*" ];
            excludes = [ "*.tfstate" ];
            priority = 9; # last
          };

          dnscontrol.includes = [ "*dnsconfig.js" ];

          shellcheck.priority = 1;
          shfmt.priority = 2;

          # nix
          deadnix = {
            inherit excludes;
            priority = 1;
          };
          nixf-diagnose = {
            inherit excludes;
            priority = 2;
          };
          statix = {
            inherit excludes;
            priority = 3;
          };
          nixfmt.priority = 4;

          # python
          ruff-check.priority = 1;
          ruff-format.priority = 2;

          ty = {
            priority = 3;
            command = pkgs.ty;
            options = [
              "check"
              "--error-on-warning"
              "--extra-search-path"
              "${pkgs.deploykitEnv}/${pkgs.deploykitEnv.sitePackages}"
            ];
            includes = [ "*.py" ];
          };
        };
      };
    };
}
