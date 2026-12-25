{
  services.openssh = {
    hostKeys = [
      {
        bits = 521;
        path = "/var/lib/secrets/ssh_host_ecdsa_nistp521_key";
        type = "ecdsa";
      }
      {
        path = "/var/lib/secrets/ssh_host_ed25519_key";
        type = "ed25519";
      }
      {
        path = "/var/lib/secrets/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
    ];
  };
}
