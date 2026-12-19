{
  config,
  inputs,
  self,
  withSystem,
  ...
}:
{
  herculesCI = {
    onEvent.pull_request.reboot = withSystem config.defaultEffectSystem (
      { pkgs, ... }:
      let
        inherit (inputs.nixbot.lib.effects { inherit pkgs; }) mkEffect;
      in
      mkEffect {
        when = {
          permission = "write";
          status = [ "succeeded" ];
        };
        checkout = true;
        lock = "infra-reboot";
        inputs = with pkgs; [
          curl
          gh
          jq
          switch-inhibitors-diff
        ];
        userSetupScript = ''
          export incoming_outpaths=${self.checks.x86_64-linux.outpaths}
        '';
        effectScript = builtins.readFile ./reboot.bash;
      }
    );
  };
}
