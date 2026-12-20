current_outpaths=$(curl -fLs "https://nixbot.nix-community.org/nix-outputs/github/nix-community/infra/master/checks.x86_64-linux.outpaths")

while IFS= read -r host; do
  current=$(jq -r --arg host "$host" '.[$host]' "$current_outpaths")
  # shellcheck disable=SC2154
  incoming=$(jq -r --arg host "$host" '.[$host] // empty' "$incoming_outpaths")

  if [[ -z $incoming ]]; then
    echo "missing $host in outpaths"
    continue
  fi

  diff=$(switch-inhibitors-diff "$current" "$incoming")

  if [[ -n $diff ]]; then
    {
      echo "===== $host ====="
      echo "$diff"
      echo
    } >>reboot
  fi
done < <(jq -r 'keys[]' "$current_outpaths")

token=$(jq -r '.git.data.token' "$HERCULES_CI_SECRETS_JSON")
export GH_TOKEN="$token"

previous=$(
  gh api \
    "repos/nix-community/infra/issues/$NIXBOT_PR_NUMBER/comments" \
    --paginate \
    --jq '.[] | select(.body | contains("infra-reboot")) | .id'
)

if [[ -s reboot ]]; then
  gh pr edit "$NIXBOT_PR_NUMBER" --add-label reboot
  {
    echo '```'
    cat reboot
    echo '```'
  } | nixbot-pr-comment --replace-marker infra-reboot
elif [[ -n $previous ]]; then
  gh pr edit "$NIXBOT_PR_NUMBER" --remove-label reboot
  echo 'no reboots' | nixbot-pr-comment --replace-marker infra-reboot
fi
