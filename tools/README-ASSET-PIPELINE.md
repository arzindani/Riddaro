# Riddaro asset pipeline

This pipeline generates draft assets, cleans them in Inkscape, and exports
transparent PNG files for Flutter.

## Installed tools

- Python 3.11
- Inkscape at `C:\Program Files\Inkscape\bin\inkscape.exe`

## Generate a draft with Pollinations

No API key is required for the default provider:

```powershell
python tools\asset_pipeline.py generate `
  --prompt "A friendly flat vector icon of a red fox, transparent background, clean silhouette, game icon" `
  --output app\assets\generated\fox.png `
  --width 1024 `
  --height 1024 `
  --seed 42
```

Prompt the generator for a transparent or solid background, then review the
license and usage terms for the provider before commercial use.

## Generate a draft with Venice AI

Venice CLI 2.1.0 is installed. Configure it once without placing the key in
this repository:

```powershell
$env:VENICE_API_KEY = Read-Host "Venice API key"
[Environment]::SetEnvironmentVariable("VENICE_API_KEY", $env:VENICE_API_KEY, "User")
```

Then list image models and generate an asset:

```powershell
venice models --type image --format json
python tools\asset_pipeline.py generate `
  --provider venice `
  --venice-model <model-name> `
  --prompt "friendly flat vector fox, transparent background, clean silhouette" `
  --output app\assets\generated\fox.png `
  --width 1024 `
  --height 1024
```

The key should remain in your Windows user environment or Venice CLI config.
Never add it to `.env`, source files, commit history, or logs.

If Venice returns `API key USD spend limit exceeded`, generation is blocked
until the API key's spending limit or account balance is updated. The pipeline
will report the request error instead of attempting to charge another provider.

## Export an SVG

```powershell
python tools\asset_pipeline.py export `
  --source app\assets\source\fox.svg `
  --output app\assets\generated\fox-1024.png `
  --width 1024 `
  --height 1024
```

## Optional local ComfyUI

Local generation is useful for private, repeatable assets but is slower on this
machine because it only has integrated Intel graphics.

Run:

```powershell
.\tools\setup_comfyui.ps1
```

This clones ComfyUI beside the Riddaro repository, creates a Python virtual
environment, and installs CPU PyTorch dependencies. Download a small model
into `ComfyUI\models\checkpoints` before starting ComfyUI.

Start ComfyUI:

```powershell
cd ..\ComfyUI
.\venv\Scripts\python.exe main.py --cpu --listen 127.0.0.1 --port 8188
```

Submit a saved API-format ComfyUI workflow:

```powershell
python tools\asset_pipeline.py generate `
  --provider comfyui `
  --workflow app\assets\workflows\text-to-image.json `
  --prompt-node 6 `
  --prompt "friendly flat vector fox, transparent background"
```

ComfyUI API jobs require a workflow export, and their output-node mapping is
provider-specific. The generator submits the job; the downloaded asset must be
saved through the same workflow.
