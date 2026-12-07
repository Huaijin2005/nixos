{ inputs, lib, ... }:

{
  imports = [ inputs.dms.homeModules.dank-material-shell ];

  programs.dank-material-shell = {
    enable = lib.mkDefault true;

    systemd = {
      enable = lib.mkDefault true;
      restartIfChanged = lib.mkDefault true;
    };

    enableSystemMonitoring = lib.mkDefault true;
    enableDynamicTheming = lib.mkDefault true;
    enableAudioWavelength = lib.mkDefault true;
    enableCalendarEvents = lib.mkDefault false;
    enableVPN = lib.mkDefault false;
    enableClipboardPaste = lib.mkDefault true;
    managePluginSettings = lib.mkDefault false;
  };
}
