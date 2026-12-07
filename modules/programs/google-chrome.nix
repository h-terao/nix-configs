{ delib, ... }:
delib.module {
  name = "programs.google-chrome";
  options = delib.singleEnableOption false;

  home.ifEnabled = {
    programs.google-chrome.enable = true;
  };
}
