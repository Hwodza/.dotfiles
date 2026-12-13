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
    services.matter-server = {
      enable = true;
      extraArgs = {
        primary-interface = "enp4s0f4u2";
      };
    };

    services.openthread-border-router = {
      enable = true;
      backboneInterfaces = ["enp4s0f4u2"];
      radio = {
        device = "/dev/serial/by-id/usb-SONOFF_SONOFF_Dongle_Plus_MG24_4a7e039a96a7f0118cd51979756bfb40-if00-port0";
        baudRate = 115200;
        flowControl = false;
      };
      rest = {
        listenAddress = "127.0.0.1";
        listenPort = 8081;
      };
    };

    services.music-assistant = {
      enable = true;
      openFirewall = true; # exists on unstable
      providers = ["spotify" "sendspin"];
      package = unstablePkgs.music-assistant;
    };

    # Needed for spotify soloist because spotify likes to gatekeep their bullshit
    programs.nix-ld.enable = true;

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
        "matter"
        "thread"
        "otbr"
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
    services.avahi = {
      enable = true;
      allowInterfaces = ["enp4s0f4u2"];
    };
    # Serial access for the Sonoff dongle (shows up as ttyUSB/ttyACM)
    users.users.hass.extraGroups = ["dialout"];

    networking.firewall.allowedTCPPorts = [8123 8095 8097 8927];
    networking.firewall.interfaces."enp4s0f4u2".allowedUDPPorts = [5353];
    networking.firewall.checkReversePath = "loose";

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
