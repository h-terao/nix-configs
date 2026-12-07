{ delib, ... }:
delib.module {
  name = "programs.brave";
  options = delib.singleEnableOption false;

  home.ifEnabled = {
    programs.brave.enable = true;
  };
}
