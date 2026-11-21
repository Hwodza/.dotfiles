# modules/home-assistant.nix
{inputs, ...}: {
  flake.nixosModules.home-assistant = {
    config,
    pkgs,
    ...
  }: let
    system = pkgs.stdenv.hostPlatform.system;
    unstablePkgs = import inputs.nixpkgs-unstable {
      inherit system;
      config = pkgs.config;
    };
  in {
    services.music-assistant = {
      enable = true;
      openFirewall = true; # exists on unstable
      providers = ["spotify" "sendspin"];
      package = unstablePkgs.music-assistant;
    };

    systemd.services.music-assistant.environment = {
      MASS_APP_VAR_SPOTIFY_CLIENT_ID = "9d0e5c33f4aa4198942b992f238339c3";
    };

    services.home-assistant = {
      enable = true;
      package = unstablePkgs.home-assistant.overrideAttrs (oldAttrs: {
        doInstallCheck = false;
      });

      # Components whose Python deps are built into the HA package.
      # Setting this replaces the module default, so default_config is listed explicitly.
      extraComponents = [
        "default_config"
        "met"
        "mobile_app"
        "zha"
        "kodi"
        "dlna_dmr"
        "ssdp"
        "media_source"
        "music_assistant"
      ];

      config = {
        default_config = {};

        # Behind cloudflared -> 127.0.0.1:8123
        http = {
          # server_host = ["127.0.0.1" "::1"]; # loopback only; remove to also allow LAN access
          server_port = 8123;
          use_x_forwarded_for = true;
          trusted_proxies = ["127.0.0.1" "::1"];
        };

        homeassistant = {
          media_dirs = {
            local = "/var/lib/hass/media";
          };
          internal_url = "http://192.168.8.121:8123";
        };

        recorder = {
          purge_keep_days = 30;
          commit_interval = 5;
        };

        # UI-managed automations/scenes/scripts live in writable files
        "automation ui" = "!include automations.yaml";
        "scene ui" = "!include scenes.yaml";
        "script ui" = "!include scripts.yaml";
      };
    };

    # Serial access for the Sonoff dongle (shows up as ttyUSB/ttyACM)
    users.users.hass.extraGroups = ["dialout"];

    networking.firewall.allowedTCPPorts = [8123 8095 8097 8927];

    # The !include targets must exist, owned by hass
    systemd.tmpfiles.rules = [
      "f ${config.services.home-assistant.configDir}/automations.yaml 0644 hass hass - []"
      "f ${config.services.home-assistant.configDir}/scenes.yaml 0644 hass hass - []"
      "f ${config.services.home-assistant.configDir}/scripts.yaml 0644 hass hass - {}"
      "d ${config.services.home-assistant.configDir}/media 0750 hass hass -"
    ];

    # Only needed once you add integrations with API keys. Then reference them
    # in the config as `!secret name`.
    # sops.secrets."home-assistant/secrets.yaml" = {
    #   sopsFile = ../secrets/home-assistant.yaml;
    #   owner = "hass";
    #   path = "${config.services.home-assistant.configDir}/secrets.yaml";
    #   restartUnits = ["home-assistant.service"];
    # };
  };
}
