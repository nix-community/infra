{
  perSystem =
    { pkgs, ... }:
    {
      devShells = {
        default =
          with pkgs;
          mkShellNoCC {
            packages = [
              deploykitEnv
              jq
              sops
              ssh-to-age
              tack
              yq-go
            ];
          };
      };
    };
}
