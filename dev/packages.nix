{
  final,
  inputs,
  prev,
  ...
}:
{
  deploykitEnv = final.python3.withPackages (ps: [
    ps.deploykit
    ps.invoke
  ]);
  hydraPackages = import ./hydra-packages.nix {
    inherit final inputs;
  };
  nixbot-cli = final.symlinkJoin {
    name = "nixbot-cli";
    paths = [ inputs.nixbot.packages.${final.stdenv.hostPlatform.system}.nixbot-cli ];
    nativeBuildInputs = [ final.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/nbo --set NIXBOT_URL "https://nixbot.nix-community.org"
    '';
  };
  nix-eval-jobs =
    (prev.nix-eval-jobs.override { nixComponents = final.nixVersions.nixComponents_2_36; })
    .overrideAttrs
      (prevAttrs: {
        version = "2.36.0";
        src = prevAttrs.src.override {
          hash = "sha256-hagMdrmYvx2TunYM5u53o11/M2CYVV59BIThROt62Lo=";
        };
      });
  rfc39 = final.rustPlatform.buildRustPackage {
    pname = "rfc39";
    version = "0-unstable-2026-09-05";
    src = final.fetchFromGitHub {
      owner = "NixOS";
      repo = "rfc39";
      rev = "9e5447bd68a580bcb641e8682b9c63b7a9ebc51e";
      hash = "sha256-c/9qZ921J0dtyo5+thVpchTOWVAVqeZRpNuhvYTCBow=";
    };
    cargoHash = "sha256-FwQbHgixrPWCw/nMqmUAQ9RRM1Vx3mI4/zUxkE+pgCM=";
    nativeBuildInputs = [ final.pkg-config ];
    buildInputs = [ final.openssl ];
    doCheck = false;
  };
  switch-inhibitors-diff = final.writeShellApplication {
    name = "switch-inhibitors-diff";
    runtimeInputs = [ final.jq ];
    text = ''
      jq \
        --raw-output \
        --null-input \
        --rawfile current "$1/switch-inhibitors" \
        --rawfile newgen "$2/switch-inhibitors" \
        '
          ($current | fromjson) as $old |
          ($newgen | fromjson) as $new |
          $old |
          to_entries |
          map(
            select(.key | in ($new)) |
            select(.value != $new.[.key]) |
            [ .key, ":", .value, "->", $new.[.key] ] | join(" ")
          ) |
          join("\n")
        '
    '';
  };
}
