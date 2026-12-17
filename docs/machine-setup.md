# Machine setup

Once per computer. A project's `.mcp.json` starts each MCP server; this
installs what the servers connect to. After a template update that changes a
pin below, repeat that app's steps.

## uv

The Blender, Houdini and ComfyUI servers run through [uv](https://docs.astral.sh/uv/getting-started/installation/).

- Windows: `powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"`
- macOS: `curl -LsSf https://astral.sh/uv/install.sh | sh`

## Blender: mcp-for-blender 2.5.0

The server is [mcp-for-blender](https://github.com/ahujasid/mcp-for-blender),
formerly `blender-mcp`. Its add-on must match the server's version.

1. Close Blender, then run `uvx mcp-for-blender==2.5.0 install-addon`.
2. In Blender 5.3: Edit > Preferences > Add-ons, enable "MCP for Blender".
3. Click Connect in the add-on's panel.
4. Point Claude Desktop at the same command, `uvx mcp-for-blender==2.5.0`, so
   both clients match the add-on.

## Houdini: fxhoudinimcp 2.32.1

The server is [fxhoudinimcp](https://github.com/healkeiser/fxhoudinimcp). Its
Houdini plugin ships inside the same package. `uv tool install` puts it in a
fixed folder for Houdini to load; `uvx` with the same version starts the server.

1. If `$HOME\houdini-mcp\scripts` exists, remove the server this template used
   before (capoomgit/houdini-mcp) and its shelf:

   ```powershell
   Remove-Item -Recurse "$HOME\houdini-mcp\scripts", "$HOME\houdini-mcp\toolbar", "$HOME\houdini-mcp\packages\houdinimcp.json"
   [Environment]::SetEnvironmentVariable("HOUDINI_MCP_DIR", $null, "User")
   ```

2. Install it once, outside any Houdini version's folder, and add a
   [package](https://www.sidefx.com/docs/houdini/ref/plugins.html) that loads
   it in every Houdini version. In PowerShell:

   ```powershell
   uv tool install fxhoudinimcp==2.32.1
   $packages = "$HOME\houdini-mcp\packages"
   New-Item -ItemType Directory -Force $packages | Out-Null
   $fx = "$(uv tool dir --bin)\fxhoudinimcp.exe"
   & $fx houdini-package --write $packages
   setx HOUDINI_PACKAGE_DIR $packages
   ```

   If `HOUDINI_PACKAGE_DIR` already names another folder, write the package
   there instead and skip the `setx`.
3. For Claude Desktop too: `& $fx install --client claude-desktop --client-only`.
4. Restart Houdini, Claude Code and Claude Desktop. Quit Prism too, tray icon
   included: a Houdini it starts gets its environment from before the `setx`.

Houdini starts the plugin itself and shows an **MCP** menu; **MCP > Start
Server** starts it again after a stop.

To move the pin: read the changelog, check every new tool against the `ask`
list in `template/.claude/settings.json.jinja`, change the version here, in
this heading and in `.mcp.json`, and rerun steps 2 and 3 on each machine.

## ComfyUI: comfy-mcp 0.12.0

The server is [comfy-mcp](https://github.com/Comfy-Org/comfy-mcp), Comfy Org's
own. It drives a running ComfyUI through
[comfy-cli](https://github.com/Comfy-Org/comfy-cli).

1. Install [ComfyUI](https://docs.comfy.org/installation/desktop/windows) and
   start it.
2. Install comfy-cli and tell the server where it is:

   ```powershell
   uv tool install "comfy-cli>=1.14.0"
   setx COMFY_BIN (Get-Command comfy).Source
   comfy tracking disable
   ```
3. Keep models outside any project folder. ComfyUI Desktop sets the folder in
   its settings; a portable install reads
   [`extra_model_paths.yaml`](https://docs.comfy.org/development/core-concepts/models).
4. Restart Claude Code.

## reMarkable: remarkable-mcp 2.1.0 in Podman

The server is [remarkable-mcp](https://github.com/sammorrowdrums/remarkable-mcp),
read-only, in a container so its token stays in a Podman secret.

1. Install [Podman](https://podman.io/docs/installation) and start its machine:
   `podman machine init` then `podman machine start`.
2. From an AllesGlatt checkout, build the image:
   `podman build -t localhost/remarkable-mcp:2.1.0 containers/remarkable-mcp`.
3. Get a one-time code at <https://my.remarkable.com/device/desktop/connect>
   and register, with the code in place of `YOURCODE`:

   ```powershell
   podman run --rm --entrypoint sh localhost/remarkable-mcp:2.1.0 -c 'remarkable-mcp --register "$0" 1>&2 && cat ~/.rmapi' YOURCODE | podman secret create remarkable_token -
   ```

The token goes into the secret and never into a file.

## Optional: fewer backup files

Houdini saves a copy of the old scene into `backup/`, next to the scene, every
time you save. It never deletes these copies. To keep only the newest 5, run
`setx HOUDINI_MAX_BACKUP_FILES 5` and restart Houdini
([docs](https://www.sidefx.com/docs/houdini/ref/env.html)).

Maya's incremental saves and autosaves are off by default and have no limit
once turned on. For incremental saves, open the options box next to
File > Save Scene and tick Limit incremental saves. For autosaves, tick Limit
autosaves in Windows > Settings/Preferences > Preferences > Files/Projects.
