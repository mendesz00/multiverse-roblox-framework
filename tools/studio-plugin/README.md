# Multiverse Studio Inspector 0.1

Read-only local Roblox Studio plugin with a docked panel, bounded project/selection inventory, static catalog of framework modules, skill factories and project presets, and a copyable on-screen report (copy behavior depends on Studio). It never reads script source or publishes, edits, installs, uploads or persists project data.

## Build and install

From the repository root:
```sh
lune run tools/studio-plugin/tests/run.luau
rojo build tools/studio-plugin/default.project.json -o MultiverseStudioPlugin.rbxm
```

Or download the studio-plugin artifact from a successful Actions run. Check SHA256SUMS.txt and review the source. In Studio, use the Plugins Folder command under the Plugins tab if available, put the .rbxm in the local plugins folder and restart Studio. Alternatively follow the official [local plugin workflow](https://create.roblox.com/docs/studio/plugins) with the built script model in a disposable place. Remove any imported development script from the place after local installation. Do not install in a production project until you have reviewed the plugin and validated it in an isolated session.

Open Plugins > Multiverse > Inspector. The widget offers Scan project, Scan selection, Catalog and Help / privacy. Scan project covers selected existing services; selection scan is useful for very large hierarchies. The limit is 5,000 examined references and depth 48. GetChildren can still allocate a full sibling list. The scan is synchronous and bounded in visits, not a guaranteed frame-time budget.

## Studio acceptance checklist (pending)

1. Install locally in a disposable project; open and close the dock, resize to its minimum dimensions, test catalog scrolling.
2. Add known counts of parts, scripts, remotes and GUI objects; verify exact class counts from a narrow selection. Select overlapping roots; verify no double counting.
3. Check empty selection, nested objects, 5,000+ objects, running Play block and plugin unload/reload.
4. Confirm the place remains unchanged, no permission request for HTTP/script injection appears, and report contains no names, IDs, source or raw error details.
5. Record Studio version, OS, Output, screenshots and actual results. Test copying report text if needed.

CI validates pure audit logic, catalog parity, Luau syntax and model compilation. It cannot confirm the dock, plugin installation, Studio permissions or runtime behavior. This is an inspector, not an automated security scanner or profiler. No engine-level measurement is implied.

## API sources

- https://create.roblox.com/docs/reference/engine/classes/Plugin
- https://create.roblox.com/docs/reference/engine/datatypes/DockWidgetPluginGuiInfo
- https://create.roblox.com/docs/studio/plugins
- https://create.roblox.com/docs/reference/engine/classes/TextBox
- https://lune-org.github.io/docs/api-reference/luau/

## Português

Plugin local de diagnóstico estrutural. Abra somente um place isolado, instale o arquivo .rbxm após revisar o código, e use Scan selection para uma inspeção restrita. A lista de skills é uma recomendação heurística: geração e instalação continuam externas e manuais. O relatório fica na interface; nenhuma informação é enviada pela internet.
