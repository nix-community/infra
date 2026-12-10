{
  imports = [
    ../../shared/security.nix
  ];

  security.sudo.adminNeedsPassword = false;
}
