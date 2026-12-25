{
  imports = [
    ../../shared/security.nix
  ];

  services.openssh.prependConfig = ''
    # remove when macos ssh >= 10.6p2
    CASignatureAlgorithms +ssh-mldsa44-ed25519
    # enableRecommendedAlgorithms from
    # https://github.com/NixOS/nixpkgs/blob/8e55e449236f4c85006938cd643fb740e61fce4f/nixos/modules/services/networking/ssh/sshd.nix
    Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr
    KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512,sntrup761x25519-sha512@openssh.com,curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group-exchange-sha256
    Macs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,umac-128-etm@openssh.com
  '';
}
