{
  shell.tmux = {
    autoAttach = true;
    weather = {
      latitude = "43.1566";
      longitude = "-77.6088";
      timezone = "America/New_York";
      unit = "fahrenheit";
    };
  };

  xdg.configFile."tz/conf.toml".text = ''
    [[zones]]
    id = "America/Los_Angeles"
    name = "Seattle"

    [[zones]]
    id = "Europe/Berlin"
    name = "Poland"

    [[zones]]
    id = "Asia/Kolkata"
    name = "India"
  '';

  programs.zsh.shellAliases = {
    scrcpy = "scrcpy --no-audio --stay-awake --turn-screen-off";
    scrcpy-wifi = "scrcpy --no-audio --stay-awake --turn-screen-off --tcpip";
  };
}
