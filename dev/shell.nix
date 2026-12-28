{
  perSystem =
    { pkgs, ... }:
    {
      devShells = {
        default =
          with pkgs;
          mkShellNoCC {
            packages = [
              age
              deploykitEnv
              jq
              sops
              tack
              yq-go
            ];
          };
      };
    };
}
