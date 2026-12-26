$ErrorActionPreference = "Stop"

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$comfyRoot = Join-Path (Split-Path -Parent $repositoryRoot) "ComfyUI"

if (-not (Test-Path $comfyRoot)) {
    git clone https://github.com/comfyanonymous/ComfyUI.git $comfyRoot
}

Set-Location $comfyRoot

$python = (Get-Command python.exe).Source
& $python -m venv venv
$venvPython = Join-Path $comfyRoot "venv\Scripts\python.exe"

& $venvPython -m pip install --upgrade pip
& $venvPython -m pip install torch torchvision torchaudio
& $venvPython -m pip install -r requirements.txt

Write-Host "ComfyUI installed at $comfyRoot"
