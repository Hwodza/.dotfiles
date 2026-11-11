{self, ...}: {
  flake.nixosModules.general = {
    pkgs,
    config,
    ...
  }: {
    users.users.${config.preferences.user.name} = {
      isNormalUser = true;
      description = "${config.preferences.user.name}'s account";
      home = config.preferences.user.homeDirectory;
      extraGroups = ["wheel" "networkmanager" "adbusers" "dialout"];
      shell = self.packages.${pkgs.stdenv.hostPlatform.system}.environment;
    };
  };
}
