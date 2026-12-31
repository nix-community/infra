{
  services.openssh = {
    hostKeys = [
      {
        path = "/var/lib/secrets/ssh_host_ed25519_key";
        type = "ed25519";
      }
      {
        path = "/var/lib/secrets/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
      {
        path = "/var/lib/secrets/ssh_host_mldsa87_p384_key";
        type = "mldsa87-p384";
      }
    ];
  };
}
