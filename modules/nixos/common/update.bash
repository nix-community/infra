arch=$(uname -m)
hostname=$(uname -n)
p=$(curl -L "https://nixbot.nix-community.org/nix-outputs/github/nix-community/infra/master/checks.$arch-linux.host-$hostname")

export NIXOS_REBUILD_NO_SYSTEMD_RUN=1

cancel_reboot() {
  if [[ -e /run/systemd/shutdown/scheduled ]]; then
    shutdown -c
    kexec --unload
  fi
}

if [[ "$(readlink /run/current-system)" == "$p" ]]; then
  cancel_reboot
  exit 0
fi

nix-store --option narinfo-cache-negative-ttl 0 --realise "$p"

echo -n "Checking switch inhibitors..."

diff="$(
  jq \
    --raw-output \
    --null-input \
    --rawfile current "/run/current-system/switch-inhibitors" \
    --rawfile newgen "$p/switch-inhibitors" \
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
)"

if [[ -n $diff ]]; then
  echo
  echo "There are changes in the switch inhibitors:"
  echo
  echo "$diff"
  echo
  nixos-rebuild boot --store-path "$p"
  # don't use kexec if system is virtualized, reboots are fast enough
  if ! systemd-detect-virt -q; then
    kexec --load "$p"/kernel --initrd="$p"/initrd --append="$(cat "$p"/kernel-params) init=$p/init"
  fi
  if [[ ! -e /run/systemd/shutdown/scheduled ]]; then
    shutdown -r "+$(shuf -i 5-60 -n 1)"
  fi
else
  echo "done"
  cancel_reboot
  nixos-rebuild switch --store-path "$p"
fi
