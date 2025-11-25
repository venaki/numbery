Unity MCP Prototype

Setup
- Clone with submodules: `git clone --recurse-submodules https://github.com/bagelcode-pcs/Unity_MCP_Prototype.git`
- Or, after cloning: `git submodule update --init --recursive`

Unity Version
- Editor: `6000.2.2f1`

Project Files
- `*.csproj` and the solution are not tracked. Open the project in Unity and use `Assets > Open C# Project` (or open in Rider/VS) to regenerate IDE project files.

Notes
- Submodules used:
  - `Abyss` → `bagelcode-packages/abyss-fonts`
  - `Packages/abyss-fonts` → `bagelcode-packages/abyss-fonts`
  - `Samples/abyss-shared` → `bagelcode-packages/abyss-shared`
- If submodule refs move, run: `git submodule sync && git submodule update --init --recursive`
