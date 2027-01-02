# https://developer.apple.com/forums/thread/865453
# interim fix for macos 27
{
  launchd.daemons.audiomxd-fix = {
    script = ''
      while true; do
        for p in audiomxd PerfPowerServices; do
          /usr/bin/pkill -STOP -x $p || true
        done
        sleep 5
      done
    '';
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = true;
    };
  };
}
