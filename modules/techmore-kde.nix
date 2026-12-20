{ config, lib, pkgs, ... }:
let
  webApp = name: url: pkgs.makeDesktopItem {
    name = "techmore-" + lib.toLower name;
    desktopName = name;
    exec = "${lib.getExe pkgs.brave} --app=${url}";
    icon = "brave-browser";
    categories = [ "Network" ];
  };
in
{
  config = lib.mkIf (config.aurora.desktop == "kde") {
    # This native desktop trial does not ship the cross-architecture guest overlay.
    aurora.fexMesa.enable = lib.mkDefault false;

    # Intercept before KWin sees Meta+V. Preserve Ctrl and all other Meta keys.
    # This acts on all keyboards, including external Super keys.
    services.keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings.meta = {
          c = "C-c";
          v = "C-v";
        };
      };
    };

    hardware.bluetooth.enable = lib.mkDefault true;
    hardware.bluetooth.powerOnBoot = lib.mkDefault true;
    environment.systemPackages = [
      pkgs.brave
      (webApp "ChatGPT" "https://chatgpt.com/")
      (webApp "Gmail" "https://mail.google.com/")
    ];
    # Full browser and both launchers use the same normal browser profile.
    xdg.mime.defaultApplications = {
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
      "text/html" = "brave-browser.desktop";
    };
  };
}
