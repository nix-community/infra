{
  imports = [
    ../../shared/security.nix
  ];

  # remove when macos ssh >= 10.6p2
  services.openssh.prependConfig = ''
    CASignatureAlgorithms +ssh-mldsa44-ed25519
  '';
}
