{
  imports = [ ../shared/remote-builder.nix ];

  users.knownUsers = [ "nix" ];

  services.openssh.allowUsers = [
    "nix"
  ];

  users.users.nix = {
    name = "nix";
    uid = 8765;
    home = "/Users/nix";
    createHome = true;
    shell = "/bin/zsh";
  };
}
