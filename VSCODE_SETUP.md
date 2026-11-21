# Parallax Paths — Windows / VS Code / Rojo Setup

This package upgrades the previous starter ZIP with a `default.project.json` so VS Code and Roblox Studio can share the two existing Luau scripts **without Rojo managing the generated 3D levels**.

## 1. Install tools

- Roblox Studio: https://create.roblox.com/
- Visual Studio Code: https://code.visualstudio.com/
- Git (recommended): https://git-scm.com/downloads/win
- VS Code extensions:
  - Rojo — https://marketplace.visualstudio.com/items?itemName=evaera.vscode-rojo
  - Luau Language Server — https://marketplace.visualstudio.com/items?itemName=JohnnyMorganz.luau-lsp
  - StyLua (optional) — https://marketplace.visualstudio.com/items?itemName=JohnnyMorganz.stylua

## 2. Set up Roblox Studio prototype ONE TIME

1. In Studio, create a new **Baseplate** and save it as `ParallaxPaths_Dev.rbxl` somewhere you won't accidentally overwrite.
2. In Studio Command Bar **in edit mode** (not Play), paste the full content of `INSTALL_IN_STUDIO.luau` and run it. See `README.md` for details.
3. Save the place (Ctrl+S). Verify you can press Play and see both chambers.
4. Stop Play before you connect Rojo.

Do not re-run the installer after you've made meaningful Studio edits. It regenerates the stage templates and replaces scripts/data instances named by the installer.

## 3. Open the downloaded project in VS Code

1. Unzip this ZIP anywhere, e.g. `C:\RobloxProjects\ParallaxPaths`.
2. In VS Code select **File > Open Folder**, choosing the directory that contains `default.project.json` (this same directory also contains `src`).
3. Install the **Rojo** extension in VS Code.
4. Press **Ctrl+Shift+P**, then choose **Rojo: Open Menu**.
5. If Rojo isn't installed, follow the extension's installation prompt. Alternatively, use the official installation guide: https://rojo.space/docs/v7/getting-started/installation/
6. From the Rojo menu, use **Install Roblox Studio plugin** if shown; otherwise install the matching plugin from the official guide. Restart Studio if necessary.
7. In VS Code Rojo menu, start the project/server for `default.project.json`. This serves files over localhost to Studio. If using the CLI, from the project folder run `rojo serve`.
8. In Studio's Plugins toolbar, open **Rojo** and **Connect** to the local server (normally localhost:34872).
9. When Rojo shows a change preview, review the two intended scripts and confirm. It should **NOT** remove Workspace / ServerStorage / ReplicatedStorage content created by the installer because this project only manages two scripts and sets `$ignoreUnknownInstances`.

## 4. Verify live editing

1. Open `src/ClientMain.client.luau` in VS Code.
2. Change the HUD title line `title.Text = "PARALLAX PATHS"` to `title.Text = "PARALLAX PATHS DEV"`.
3. Save the file (Ctrl+S).
4. Play-test in Roblox Studio and check that the on-screen title changes.
5. Restore the original title after the test.

**File → Studio mapping:**

| VS Code source | Roblox Studio Explorer |
|---|---|
| `src/ServerMain.server.luau` | `ServerScriptService > ParallaxServer` |
| `src/ClientMain.client.luau` | `StarterPlayer > StarterPlayerScripts > ParallaxClient` |

## 5. Routine workflow

- **VS Code**: edit scripts, save code, commit changes in Git.
- **Roblox Studio**: build 3D scenes, inspect Explorer and Properties, play-test, check Output, save / publish the place.
- Keep Rojo connected during script editing; use the **VS Code files as source of truth for these two scripts**. In-Studio edits to Rojo-managed scripts won't automatically be written back to VS Code.
- Do **not** enable Studio's separate Script Sync feature on those same managed scripts; choose one sync system per script.
- This is a **partially managed** Rojo setup: Rojo intentionally does **not** store or sync all scene geometry or saved Roblox place content.
- Keep a backup of the `.rbxl` file; save it after modifying terrain, levels, lighting, or assets.

## 6. Common issues

- **Rojo not shown in Studio:** Install the matching major-version Studio plugin and restart Studio.
- **No localhost connection:** Start Rojo from VS Code before pressing Connect; check Windows Firewall prompts for your localhost server.
- **The title didn't change:** Save the file, verify Rojo is connected to this place, then stop/restart Play.
- **Scripts duplicate or disappear:** Stop syncing, compare `default.project.json` paths with Studio Explorer and restore from saved `.rbxl`/Git before proceeding.
- **Autocomplete doesn't know an object in Studio:** Install the optional Luau Language Server Companion Studio plugin: https://create.roblox.com/store/asset/10913122509/Luau-Language-Server-Companion (verify its origin/permissions).
- **DataStore warnings:** See `README.md`. Publishing a test place and enabling appropriate API access can be necessary; do not enable access casually on a production game.

## 7. Optional Git initialization

In VS Code terminal in this folder:

```powershell
git init
git add .
git commit -m "Initial Parallax Paths prototype"
```

Version control tracks source and documentation here. Studio-only level changes still live in your saved `.rbxl` file.

## 8. Official references

- https://rojo.space/docs/v7/getting-started/new-game/
- https://create.roblox.com/docs/projects/rojo
- https://create.roblox.com/docs/scripting/sync
