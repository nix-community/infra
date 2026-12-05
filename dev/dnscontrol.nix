{
  perSystem =
    { pkgs, ... }:
    {
      devShells.dnscontrol = pkgs.mkShellNoCC { packages = [ pkgs.dnscontrol ]; };
      packages.dnscontrol-check =
        pkgs.runCommand "dnscontrol-check"
          {
            buildInputs = [
              pkgs.dnscontrol
              pkgs.typescript
            ];
            files = pkgs.lib.fileset.toSource rec {
              root = ../dnscontrol;
              fileset = pkgs.lib.fileset.unions [
                root
              ];
            };
          }
          ''
            cp --no-preserve=mode -rT $files .
            dnscontrol write-types
            tsc
            dnscontrol check
            touch $out
          '';
    };
}
