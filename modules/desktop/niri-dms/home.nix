{ inputs, lib, ... }:

{
  imports = [ inputs.dms.homeModules.dank-material-shell ];

  programs.dank-material-shell = {
    enable = lib.mkDefault true;
    systemd.enable = lib.mkDefault true;

    # Keep the optional calendar and VPN packages out of the default profile.
    enableCalendarEvents = lib.mkDefault false;
    enableVPN = lib.mkDefault false;

    # The linked DMS config directory provides plugin_settings.json.
    managePluginSettings = lib.mkDefault false;
  };
}
