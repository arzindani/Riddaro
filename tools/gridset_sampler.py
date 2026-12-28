from pathlib import Path
import subprocess
import tempfile
import PIL.ImageFilter
import json

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIRS = (
    ROOT / "samples" / "source-twemoji",
)
OUTPUT_DIR = ROOT / "samples" / "output"
GRID_SIZES = (5, 7, 10, 15)
COLORS = ((244, 162, 97), (42, 157, 143), (108, 99, 255))
PATTERN_NAMES = {
    "1f3e0": "House",
    "1f408": "Cat",
    "1f41f": "Fish",
    "1f422": "Turtle",
    "1f426": "Bird",
    "1f697": "Car",
    "1f98b": "Butterfly",
    "2693": "Anchor",
    "26f5": "Sailboat",
    "2708": "Plane",
}


def rasterize_svg(svg_path: Path, size: int = 256) -> Image.Image:
    with tempfile.NamedTemporaryFile(suffix=".png", delete=False) as output:
        png_path = Path(output.name)
    subprocess.run(
        [
            r"C:\Program Files\Google\Chrome\Application\chrome.exe",
            "--headless",
            "--disable-gpu",
            "--hide-scrollbars",
            f"--screenshot={png_path}",
            f"--window-size={size},{size}",
            svg_path.resolve().as_uri(),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    image = Image.open(png_path).convert("RGBA")
    png_path.unlink(missing_ok=True)
    canvas = Image.new("RGBA", (size, size), (247, 242, 232, 255))
    canvas.alpha_composite(image)
    return canvas.convert("L")


def downsample_bw(image: Image.Image, size: int) -> list[list[int]]:
    grayscale = image.convert("L")
    ink_mask = grayscale.point(lambda value: 0 if value < 248 else 255)
    bounds = ink_mask.getbbox()
    if bounds is not None:
        grayscale = grayscale.crop(bounds)
    fitted = grayscale.resize((size, size), Image.Resampling.LANCZOS)
    return [
        [1 if fitted.getpixel((x, y)) < 235 else 0 for x in range(size)]
        for y in range(size)
    ]


def line_runs(values: list[int]) -> list[int]:
    runs = []
    run = 0
    for value in values + [0]:
        if value:
            run += 1
        elif run:
            runs.append(run)
            run = 0
    return runs or [0]


def is_bw_unique(grid: list[list[int]]) -> bool:
    size = len(grid)
    row_clues = [line_runs(row) for row in grid]
    column_clues = [
        line_runs([grid[row][column] for row in range(size)])
        for column in range(size)
    ]
    row_candidates = []
    column_candidates = []

    for clues in row_clues:
        candidates = []
        for mask in range(1 << size):
            values = [(mask >> column) & 1 for column in range(size)]
            if line_runs(values) == clues:
                candidates.append(mask)
        row_candidates.append(candidates)

    for clues in column_clues:
        candidates = []
        for mask in range(1 << size):
            values = [(mask >> row) & 1 for row in range(size)]
            if line_runs(values) == clues:
                candidates.append(mask)
        column_candidates.append(candidates)

    solutions = 0
    board = [0] * size

    def search(row: int) -> None:
        nonlocal solutions
        if solutions >= 2:
            return
        if row == size:
            solutions += 1
            return
        for mask in row_candidates[row]:
            board[row] = mask
            valid = True
            for column in range(size):
                bit = (mask >> column) & 1
                exists = any(
                    ((column_mask >> row) & 1) == bit
                    and all(
                        ((board[previous] >> column) & 1)
                        == ((column_mask >> previous) & 1)
                        for previous in range(row)
                    )
                    for column_mask in column_candidates[column]
                )
                if not exists:
                    valid = False
                    break
            if valid:
                search(row + 1)

    search(0)
    return solutions == 1


def grid_metrics(grid: list[list[int]]) -> tuple[float, int, int]:
    size = len(grid)
    filled = sum(sum(row) for row in grid)
    density = filled / (size * size)
    occupied_rows = sum(1 for row in grid if sum(row) > 0)
    occupied_columns = sum(
        1
        for column in range(size)
        if any(grid[row][column] for row in range(size))
    )
    return density, occupied_rows, occupied_columns


def mask_similarity(
    original: Image.Image,
    grid: list[list[int]],
) -> float:
    size = len(grid)
    grayscale = original.convert("L")
    ink_mask = grayscale.point(lambda value: 0 if value < 248 else 255)
    bounds = ink_mask.getbbox()
    if bounds is not None:
        grayscale = grayscale.crop(bounds)
    target = grayscale.resize((size, size), Image.Resampling.LANCZOS)
    matching = 0
    total = size * size
    for y in range(size):
        for x in range(size):
            target_value = 1 if target.getpixel((x, y)) < 235 else 0
            if target_value == grid[y][x]:
                matching += 1
    return matching / total


def connected_components(grid: list[list[int]]) -> int:
    size = len(grid)
    seen = set()
    components = 0
    for y in range(size):
        for x in range(size):
            if grid[y][x] == 0 or (y, x) in seen:
                continue
            components += 1
            stack = [(y, x)]
            seen.add((y, x))
            while stack:
                row, column = stack.pop()
                for next_row, next_column in (
                    (row - 1, column),
                    (row + 1, column),
                    (row, column - 1),
                    (row, column + 1),
                ):
                    if (
                        0 <= next_row < size
                        and 0 <= next_column < size
                        and grid[next_row][next_column] == 1
                        and (next_row, next_column) not in seen
                    ):
                        seen.add((next_row, next_column))
                        stack.append((next_row, next_column))
    return components


def quality_gate(
    grid: list[list[int]],
    similarity: float,
) -> tuple[bool, str]:
    density, occupied_rows, occupied_columns = grid_metrics(grid)
    size = len(grid)
    components = connected_components(grid)
    if density < 0.15 or density > 0.75:
        return False, "density"
    if occupied_rows < (size * 2 // 5):
        return False, "row-coverage"
    if occupied_columns < (size * 2 // 5):
        return False, "column-coverage"
    if similarity < 0.85:
        return False, "source-mask-similarity"
    if components > 6:
        return False, "fragmentation"
    return True, "accepted"


def render_preview(
    original: Image.Image,
    grid: list[list[int]],
    colored: bool,
    name: str,
) -> Image.Image:
    size = len(grid)
    cell = 24
    panel_width = 256
    gap = 24
    canvas = Image.new(
        "RGB",
        (panel_width * 2 + gap, panel_width),
        (247, 242, 232),
    )
    canvas.paste(original.convert("RGB"), (0, 0))

    grid_image = Image.new(
        "RGB",
        (size * cell, size * cell),
        (247, 242, 232),
    )
    draw = ImageDraw.Draw(grid_image)
    source_colors = None
    if colored:
        source_sample = original.convert("RGB").resize(
            (size, size),
            Image.Resampling.NEAREST,
        )
        source_colors = source_sample.quantize(
            colors=5,
            method=Image.Quantize.MEDIANCUT,
            dither=Image.Dither.NONE,
        ).convert("RGB")
    for y, row in enumerate(grid):
        for x, value in enumerate(row):
            if not value:
                continue
            color = (
                source_colors.getpixel((x, y))
                if colored and source_colors is not None
                else (23, 32, 42)
            )
            left = x * cell
            top = y * cell
            draw.rounded_rectangle(
                (left + 2, top + 2, left + cell - 2, top + cell - 2),
                radius=3,
                fill=color,
            )
    grid_image = grid_image.resize((256, 256), Image.Resampling.NEAREST)
    canvas.paste(grid_image, (panel_width + gap, 0))
    return canvas


def colored_grid(original: Image.Image, grid: list[list[int]]) -> list[int]:
    size = len(grid)
    source_sample = original.convert("RGB").resize(
        (size, size),
        Image.Resampling.NEAREST,
    )
    quantized = source_sample.quantize(
        colors=5,
        method=Image.Quantize.MEDIANCUT,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    frequency = {}
    for y in range(size):
        for x in range(size):
            if not grid[y][x]:
                continue
            rgb = quantized.getpixel((x, y))
            if rgb[0] > 235 and rgb[1] > 235 and rgb[2] > 235:
                continue
            frequency[rgb] = frequency.get(rgb, 0) + 1
    palette = [
        rgb
        for rgb, _ in sorted(
            frequency.items(),
            key=lambda item: item[1],
            reverse=True,
        )[:4]
    ]
    if not palette:
        palette = [(23, 32, 42)]

    result = []
    for y in range(size):
        for x in range(size):
            if not grid[y][x]:
                result.append(0)
                continue
            rgb = quantized.getpixel((x, y))
            distances = [
                sum((rgb[channel] - color[channel]) ** 2 for channel in range(3))
                for color in palette
            ]
            result.append(distances.index(min(distances)) + 1)
    return result


def dart_int_list(values: list[int]) -> str:
    return "[" + ", ".join(str(value) for value in values) + "]"


def write_catalog(catalog: dict[int, list[dict[str, object]]]) -> None:
    matrices_path = ROOT / "samples" / "matrices.json"
    matrices_path.write_text(
        json.dumps(catalog, indent=2),
        encoding="utf-8",
    )

    dart_path = (
        ROOT
        / "app"
        / "lib"
        / "features"
        / "games"
        / "gridset"
        / "gridset_patterns.dart"
    )
    dart_path.parent.mkdir(parents=True, exist_ok=True)
    lines = [
        "class GridsetPattern {",
        "  const GridsetPattern({",
        "    required this.id,",
        "    required this.name,",
        "    required this.blackAndWhite,",
        "    required this.colored,",
        "  });",
        "",
        "  final String id;",
        "  final String name;",
        "  final List<int> blackAndWhite;",
        "  final List<int> colored;",
        "}",
        "",
        "const gridsetTwemojiPatterns = <int, List<GridsetPattern>>{",
    ]
    for size in sorted(catalog):
        lines.append(f"  {size}: [")
        for pattern in catalog[size]:
            lines.append("    GridsetPattern(")
            lines.append(f"      id: '{pattern['id']}',")
            lines.append(f"      name: '{pattern['name']}',")
            lines.append(
                f"      blackAndWhite: {dart_int_list(pattern['blackAndWhite'])},"
            )
            lines.append(
                f"      colored: {dart_int_list(pattern['colored'])},"
            )
            lines.append("    ),")
        lines.append("  ],")
    lines.extend(["};", ""])
    dart_path.write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    sheet_entries_bw = []
    sheet_entries_colored = []
    catalog = {size: [] for size in GRID_SIZES}
    quality_report = []
    for source_dir in SOURCE_DIRS:
        prefix = (
            "filled-" if source_dir.name == "source-filled"
            else "twemoji-" if source_dir.name == "source-twemoji"
            else "outline-"
        )
        for svg_path in sorted(source_dir.glob("*.svg")):
            original = rasterize_svg(svg_path)
            name = prefix + svg_path.stem
            for size in GRID_SIZES:
                grid = downsample_bw(original, size)
                pattern_id = svg_path.stem
                similarity = mask_similarity(original, grid)
                accepted, reason = quality_gate(grid, similarity)
                recommended_mode = (
                    "colored-only"
                    if pattern_id == "1f3e0"
                    else "bw-or-colored"
                )
                quality_report.append(
                    {
                        "id": pattern_id,
                        "name": PATTERN_NAMES.get(pattern_id, pattern_id),
                        "size": size,
                        "accepted": accepted,
                        "reason": reason,
                        "sourceMaskSimilarity": round(similarity, 4),
                        "humanReviewRequired": True,
                        "recommendedMode": recommended_mode,
                    }
                )
                catalog[size].append(
                    {
                        "id": pattern_id,
                        "name": PATTERN_NAMES.get(pattern_id, pattern_id),
                        "blackAndWhite": [
                            value
                            for row in grid
                            for value in row
                        ],
                        "colored": colored_grid(original, grid),
                        "quality": {
                            "accepted": accepted,
                            "reason": reason,
                            "sourceMaskSimilarity": round(similarity, 4),
                            "humanReviewRequired": True,
                            "recommendedMode": recommended_mode,
                        },
                    }
                )
                density, occupied_rows, occupied_columns = grid_metrics(grid)
                unique = is_bw_unique(grid) if size <= 7 else None
                print(
                    f"{name} {size}x{size}: "
                    f"density={density:.1%} "
                    f"rows={occupied_rows}/{size} "
                    f"columns={occupied_columns}/{size} "
                    f"unique={unique} "
                    f"similarity={similarity:.1%} "
                    f"quality={'accept' if accepted else 'skip:' + reason}"
                )
                for colored in (False, True):
                    suffix = "colored" if colored else "bw"
                    preview = render_preview(
                        original,
                        grid,
                        colored,
                        name,
                    )
                    preview.save(OUTPUT_DIR / f"{name}-{size}-{suffix}.png")
                if size == 15:
                    sheet_entries_bw.append(
                        (
                            name,
                            render_preview(original, grid, False, name),
                        )
                    )
                    sheet_entries_colored.append(
                        (
                            name,
                            render_preview(original, grid, True, name),
                        )
                    )

    write_catalog(catalog)
    (ROOT / "samples" / "quality.json").write_text(
        json.dumps(quality_report, indent=2),
        encoding="utf-8",
    )

    if sheet_entries_bw:
        panel_width = 536
        panel_height = 256
        columns = 2
        for suffix, entries in (
            ("bw", sheet_entries_bw),
            ("colored", sheet_entries_colored),
        ):
            rows = (len(entries) + columns - 1) // columns
            sheet = Image.new(
                "RGB",
                (panel_width * columns, panel_height * rows),
                (247, 242, 232),
            )
            for index, (_, preview) in enumerate(entries):
                column = index % columns
                row = index // columns
                sheet.paste(preview, (column * panel_width, row * panel_height))
            sheet.save(OUTPUT_DIR / f"sampler-contact-sheet-{suffix}.png")


if __name__ == "__main__":
    main()
