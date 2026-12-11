{
  imports = [
    ../../shared/security.nix
  ];

  security.sudo.extraConfig = ''
    %admin ALL = (ALL) NOPASSWD: ALL
  '';
}
