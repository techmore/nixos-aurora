{ config, lib, pkgs, ... }:
let
  touchId = pkgs.writeShellScript "touch-id-setup" ''
    dialog=${pkgs.kdePackages.kdialog}/bin/kdialog
    ctl=${pkgs.systemd}/bin/systemctl
    if "$ctl" is-active --quiet aurora-sep-ready.service &&
       ${pkgs.systemd}/bin/busctl --system --timeout=10s call net.reactivated.Fprint /net/reactivated/Fprint/Manager net.reactivated.Fprint.Manager GetDefaultDevice >/dev/null; then
      "$dialog" --title "Touch ID" --yesno "Linux detects the fingerprint reader. Open Users to configure your fingerprints? After a restart, sign in with your password first. Then lock the screen to test Touch ID." || exit 0
      exec /run/current-system/sw/bin/systemsettings kcm_users
    fi
    state=$("$ctl" show -p ActiveState --value aurora-sep-ready.service)
    case "$state" in
      failed) reason="Aurora could not activate Touch ID. Keep your existing fingerprints until the sensor and saved records have been checked." ;;
      active) reason="Aurora started Touch ID, but the fingerprint service did not return a reader." ;;
      *) reason="The reader is not ready. If you just started Linux, wait 90 seconds and try again." ;;
    esac
    details=$(${pkgs.aurora-xart}/bin/aurora-xart status 2>&1 || true)
    "$dialog" --title "Touch ID" --sorry "$reason

$details"
  '';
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

    # Use Aurora's local authenticator for newly registered passkeys.
    aurora.fido.enable = lib.mkDefault true;
    hardware.bluetooth.enable = lib.mkDefault true;
    hardware.bluetooth.powerOnBoot = lib.mkDefault true;
    environment.systemPackages = [
      pkgs.brave
      (pkgs.makeDesktopItem {
        name = "techmore-touch-id";
        desktopName = "Touch ID Setup";
        exec = "${touchId}";
        icon = "preferences-desktop-user";
        categories = [ "Settings" ];
      })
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
