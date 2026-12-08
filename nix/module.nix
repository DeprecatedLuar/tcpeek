self: { config, lib, pkgs, ... }:

let
  cfg = config.services.tcpeek;
  tomlFormat = pkgs.formats.toml { };
  sessionTarget = "graphical-session.target";
  restartDelaySec = 1;
  configDirName = "tcpeek-config";
  alwaysOnPath = [ pkgs.bash pkgs.libnotify ];

  entryFor = ip: port: value: {
    name = "${ip}/${port}.toml";
    path = if builtins.isPath value then value else tomlFormat.generate "${port}.toml" value;
  };

  entries = lib.concatLists (lib.mapAttrsToList
    (ip: ports: lib.mapAttrsToList (entryFor ip) ports)
    cfg.listeners);
in
{
  options.services.tcpeek = {
    enable = lib.mkEnableOption "the tcpeek TCP event listener";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      description = "The tcpeek package.";
    };
    path = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Packages whose binaries event commands call.";
    };
    listeners = lib.mkOption {
      type = lib.types.attrsOf (lib.types.attrsOf (lib.types.either lib.types.path tomlFormat.type));
      default = { };
      description = "Listener configs keyed by IP then port: a TOML file path or an attrset converted to TOML.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.user.services.tcpeek = {
      description = "tcpeek TCP event listener";
      wantedBy = [ sessionTarget ];
      partOf = [ sessionTarget ];
      after = [ sessionTarget ];
      path = cfg.path ++ alwaysOnPath;
      environment.TCPEEK_CONFIG_DIR = "${pkgs.linkFarm configDirName entries}";
      serviceConfig = {
        ExecStart = "${cfg.package}/bin/tcpeek";
        Restart = "on-failure";
        RestartSec = restartDelaySec;
      };
    };
  };
}
