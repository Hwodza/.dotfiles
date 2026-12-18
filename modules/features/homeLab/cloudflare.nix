{...}: {
  flake.nixosModules.homeLab-cloudflare = {config, ...}: {
    sops.secrets."cloudflareTunnelhomeLab1" = {};
    services.cloudflared = {
      enable = true;
      tunnels = {
        "7fa77531-bf82-4583-818d-51a588c68614" = {
          credentialsFile = "${config.sops.secrets."cloudflareTunnelhomeLab1".path}";
          default = "http_status:404";
          ingress = {
            "server1.odza.dev" = "ssh://127.0.0.1:22";
            "supernote.odza.dev" = "http://127.0.0.1:8082";
            "miniflux.odza.dev" = "http://127.0.0.1:8080";
            "vaultwarden.odza.dev" = "http://127.0.0.1:8222";
            "microbin.odza.dev" = "http://127.0.0.1:8090";
            "home-assistant.odza.dev" = "http://127.0.0.1:8123";
            "music-assistant.odza.dev" = "http://127.0.0.1:8095";
            "sendspin.odza.dev" = "http://127.0.0.1:8927";
          };
        };
      };
    };
  };
  flake.nixosModules.homeCompute1-cloudflare = {config, ...}: {
    sops.secrets."cloudflareTunnelHomeCompute1" = {};
    services.cloudflared = {
      enable = true;
      tunnels = {
        "79bd22eb-935e-4e2b-96b4-57e24ca3cc5e" = {
          credentialsFile = "${config.sops.secrets."cloudflareTunnelHomeCompute1".path}";
          default = "http_status:404";
          ingress = {
            "homeCompute1.odza.dev" = "ssh://127.0.0.1:22";
          };
        };
      };
    };
  };

  flake.nixosModules.tail-cloudflare = {config, ...}: {
    sops.secrets."cloudflareTunneltail" = {};
    services.cloudflared = {
      enable = true;
      tunnels = {
        "445bd463-f7f2-457d-b1bb-99492288e743" = {
          credentialsFile = "${config.sops.secrets."cloudflareTunneltail".path}";
          default = "http_status:404";
          ingress = {
            "tail.odza.dev" = "ssh://127.0.0.1:22";
          };
        };
      };
    };
  };
}
