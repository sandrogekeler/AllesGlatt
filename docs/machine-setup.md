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

## Houdini: capoomgit/houdini-mcp at de4fd93

The server is [houdini-mcp](https://github.com/capoomgit/houdini-mcp). It has
no releases, so the pin is a commit.

1. Clone it once, outside any Houdini version's folder, and add a
   [package](https://www.sidefx.com/docs/houdini/ref/plugins.html) that puts
   it on the path of every Houdini version. In PowerShell:

   ```powershell
   $root = "$HOME\houdini-mcp"
   $dir = "$root\scripts\python\houdinimcp"
   git clone https://github.com/capoomgit/houdini-mcp $dir
   git -C $dir checkout de4fd93acc207fc57c02b330d421461f5963a945
   New-Item -ItemType Directory -Force "$root\packages" | Out-Null
   @{ hpath = $root.Replace('\', '/') } | ConvertTo-Json | Set-Content "$root\packages\houdinimcp.json"
   New-Item -ItemType Directory -Force "$root\toolbar" | Out-Null
   irm https://raw.githubusercontent.com/sandrogekeler/AllesGlatt/main/shelves/houdini-mcp.shelf -OutFile "$root\toolbar\houdini-mcp.shelf"
   setx HOUDINI_PACKAGE_DIR "$root\packages"
   setx HOUDINI_MCP_DIR $dir
   ```

   If `HOUDINI_PACKAGE_DIR` is already set, copy `houdinimcp.json` into that
   folder instead of the first `setx`.
2. Restart Houdini and Claude Code.
3. In Houdini, click the **+** at the right end of the shelf tabs and tick
   **MCP**, once. The tab stays in every Houdini version that loads the package.

Each Houdini session, click **Start MCP** on the MCP shelf before Claude uses
Houdini. Without the shelf, the Python Shell does the same:
`import houdinimcp; houdinimcp.start_server()`.

To move the pin: read the diff, check out the newer commit, and change the
commit here and in this heading.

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
