# tcpeek

TCP event listener daemon that executes shell commands based on incoming TCP messages.

## Use Case

React to events from tools like [Kanata](https://github.com/jtroo/kanata) that broadcast state changes over TCP. Example: change window border colors when keyboard layers change.

## Install

```bash
go build -o tcpeek ./cmd/tcpeek
```

### NixOS

The flake ships a NixOS module, built for [luxos](https://github.com/DeprecatedLuar/luxos) and usable on any NixOS.

```nix
imports = [ inputs.tcpeek.nixosModules.default ];
services.tcpeek = {
  enable = true;
  path = [ pkgs.some-tool ];                          # commands your events call
  listeners."127.0.0.1"."9999" = ./9999.toml;          # or an attrset: { events.nav = "..."; }
};
```

## Configuration

Config files live at `$TCPEEK_CONFIG_DIR/{IP}/{PORT}.toml` if `TCPEEK_CONFIG_DIR` is set, otherwise `$XDG_CONFIG_HOME/tcpeek/{IP}/{PORT}.toml`, falling back to `~/.config/tcpeek/{IP}/{PORT}.toml`.

Example: `~/.config/tcpeek/127.0.0.1/9999.toml`

```toml
[events]
"nav" = "border-ctl --color blue"
"base" = "border-ctl --color gray"
```

When tcpeek receives `nav` on port 9999, it runs `border-ctl --color blue`.

## Usage

```bash
tcpeek            # run in the foreground (single instance)
tcpeek stop       # stop the running instance
tcpeek reconnect  # re-establish TCP connections
```

tcpeek does not background itself; run it under a supervisor such as a systemd user service.

## License

MIT
