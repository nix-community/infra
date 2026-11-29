{
  config,
  lib,
  withSystem,
  ...
}:
let
  commit = "update lock";
in
{
  herculesCI = herculesCI: {
    onSchedule.update-lock = {
      outputs.effects = withSystem config.defaultEffectSystem (
        { hci-effects, pkgs, ... }: {
          update-lock = hci-effects.flakeUpdate {
            gitRemote = herculesCI.config.repo.remoteHttpUrl;
            createPullRequest = true;
            pullRequestTitle = commit;
            baseMergeBranch = "master";
            baseMergeMethod = "reset";
            updateBranch = "update-lock";
            module.git.update.script = lib.mkForce ''
              export PATH="${lib.makeBinPath [ pkgs.tack ]}:$PATH"
              tack init --resolver
              tack update
              git add .tack
              if git diff --cached --quiet; then
                echo "Nothing to commit."
              else
                git commit -m "${commit}"
              fi
            '';
          };
        }
      );
      when = {
        hour = [ 0 ];
        minute = 0;
        # hack, onSchedule effect that never runs
        dayOfMonth = 32;
      };
    };
  };
}
