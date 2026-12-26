import argparse
import json
import os
import shutil
import subprocess
import sys
import urllib.parse
import urllib.request
from pathlib import Path


POLLINATIONS_URL = "https://image.pollinations.ai/prompt"


def generate_pollinations(prompt: str, width: int, height: int, seed: int, output: Path) -> None:
    encoded_prompt = urllib.parse.quote(prompt)
    query = urllib.parse.urlencode(
        {
            "width": width,
            "height": height,
            "seed": seed,
            "nologo": "true",
            "model": "flux",
        }
    )
    url = f"{POLLINATIONS_URL}/{encoded_prompt}?{query}"
    request = urllib.request.Request(
        url,
        headers={"User-Agent": "Riddaro asset pipeline/1.0"},
    )

    output.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(request, timeout=180) as response:
        content_type = response.headers.get("Content-Type", "")
        if not content_type.startswith("image/"):
            raise RuntimeError(f"Generator returned unexpected content type: {content_type}")
        output.write_bytes(response.read())


def generate_comfyui(
    prompt: str,
    server: str,
    workflow: Path,
    prompt_node: str,
    output: Path,
) -> None:
    workflow_data = json.loads(workflow.read_text(encoding="utf-8"))
    node = workflow_data.get("prompt", workflow_data)

    if prompt_node not in node:
        raise RuntimeError(
            f"Prompt node {prompt_node!r} was not found in the ComfyUI workflow"
        )

    prompt_inputs = node[prompt_node].get("inputs")
    if not isinstance(prompt_inputs, dict):
        raise RuntimeError(f"ComfyUI node {prompt_node!r} has no inputs")
    prompt_inputs["text"] = prompt

    request = urllib.request.Request(
        f"{server.rstrip('/')}/prompt",
        data=json.dumps({"prompt": node}).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        result = json.loads(response.read().decode("utf-8"))

    prompt_id = result.get("prompt_id")
    if not prompt_id:
        raise RuntimeError(f"ComfyUI did not return a prompt_id: {result}")

    raise RuntimeError(
        "ComfyUI submitted successfully "
        f"(prompt_id={prompt_id}), but automatic output download is not configured. "
        "Use the ComfyUI output folder or add the output-node mapping."
    )


def generate_venice(
    prompt: str,
    width: int,
    height: int,
    count: int,
    model: str | None,
    output: Path,
) -> None:
    appdata = os.environ.get("APPDATA")
    venice = str(Path(appdata) / "npm" / "venice.cmd") if appdata else None
    if not venice or not Path(venice).exists():
        venice = shutil.which("venice.cmd") or shutil.which("venice")
    if not venice or not (Path(venice).exists() if venice.endswith(".cmd") else shutil.which(venice)):
        raise RuntimeError("Venice CLI is not installed")

    if not os.environ.get("VENICE_API_KEY"):
        config = Path.home() / ".venice" / "config.json"
        if not config.exists():
            raise RuntimeError(
                "Venice API key is not configured. Set VENICE_API_KEY or run "
                "'venice config init'."
            )
        try:
            venice_config = json.loads(config.read_text(encoding="utf-8"))
        except json.JSONDecodeError as error:
            raise RuntimeError(f"Could not read Venice CLI config: {error}") from error
        if not venice_config.get("api_key"):
            raise RuntimeError(
                "Venice API key is not configured. Set VENICE_API_KEY or run "
                "'venice config init'."
            )

    output.parent.mkdir(parents=True, exist_ok=True)
    command = [
        venice,
        "image",
        "--output",
        str(output),
        "--width",
        str(width),
        "--height",
        str(height),
        "--count",
        str(count),
        "--format",
        "json",
        prompt,
    ]
    if model:
        command.extend(["--model", model])

    subprocess.run(command, check=True)
    if not output.exists():
        raise RuntimeError(f"Venice did not create the requested output: {output}")


def export_asset(source: Path, output: Path, width: int, height: int, inkscape: str) -> None:
    if source.suffix.lower() not in {".svg", ".png"}:
        raise RuntimeError(f"Unsupported source format: {source.suffix}")

    output.parent.mkdir(parents=True, exist_ok=True)
    if source.suffix.lower() == ".png":
        import shutil

        shutil.copyfile(source, output)
        return

    import subprocess

    command = [
        inkscape,
        str(source),
        "--export-filename",
        str(output),
        "--export-width",
        str(width),
        "--export-height",
        str(height),
    ]
    subprocess.run(command, check=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate and export Riddaro assets")
    subcommands = parser.add_subparsers(dest="command", required=True)

    generate = subcommands.add_parser("generate")
    generate.add_argument("--prompt", required=True)
    generate.add_argument("--output", required=True, type=Path)
    generate.add_argument("--width", type=int, default=1024)
    generate.add_argument("--height", type=int, default=1024)
    generate.add_argument("--seed", type=int, default=42)
    generate.add_argument(
        "--provider",
        choices=["pollinations", "comfyui", "venice"],
        default="pollinations",
    )
    generate.add_argument("--server", default="http://127.0.0.1:8188")
    generate.add_argument("--workflow", type=Path)
    generate.add_argument("--prompt-node", default="6")
    generate.add_argument("--venice-model")
    generate.add_argument("--count", type=int, default=1)

    export = subcommands.add_parser("export")
    export.add_argument("--source", required=True, type=Path)
    export.add_argument("--output", required=True, type=Path)
    export.add_argument("--width", type=int, default=1024)
    export.add_argument("--height", type=int, default=1024)
    export.add_argument(
        "--inkscape",
        default=r"C:\Program Files\Inkscape\bin\inkscape.exe",
    )

    args = parser.parse_args()

    try:
        if args.command == "generate":
            if args.provider == "pollinations":
                generate_pollinations(
                    args.prompt,
                    args.width,
                    args.height,
                    args.seed,
                    args.output,
                )
            elif args.provider == "venice":
                generate_venice(
                    args.prompt,
                    args.width,
                    args.height,
                    args.count,
                    args.venice_model,
                    args.output,
                )
            else:
                if not args.workflow:
                    raise RuntimeError("ComfyUI generation requires --workflow")
                generate_comfyui(
                    args.prompt,
                    args.server,
                    args.workflow,
                    args.prompt_node,
                    args.output,
                )
        else:
            export_asset(
                args.source,
                args.output,
                args.width,
                args.height,
                args.inkscape,
            )
    except Exception as error:
        print(f"Error: {error}", file=sys.stderr)
        return 1

    print(args.output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
