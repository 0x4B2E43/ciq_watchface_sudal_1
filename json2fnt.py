import json
import os
from typing import Any, Dict

from PIL import Image, ImageDraw

# Constants
JSON_PATH = os.path.join("resources", "json", "patterns.json")
FONTS_DIR = os.path.join("resources", "fonts")
ICON_START_CODE = 0xE000


def generate_font(
    json_data: Dict[str, Any],
    output_name: str,
    dot_size: int,
    dot_spacing: int,
    char_spacing: int,
    shape: str = "circle",
) -> None:
    """Generates a bitmap font (.fnt and .png) from JSON patterns.

    Args:
        json_data: Dictionary containing font patterns (digits, letters, icons).
        output_name: Base name for the output files.
        dot_size: Size of each dot in pixels.
        dot_spacing: Spacing between dots in pixels.
        char_spacing: Spacing between characters in pixels. If None, uses dot_spacing.
        shape: Shape of the dots ('circle' or 'square').
    """
    if char_spacing is None:
        char_spacing = dot_spacing

    print(
        f"Generating {output_name} (size={dot_size}, spacing={dot_spacing}, char_spacing={char_spacing})..."
    )

    # 1. Prepare character data
    chars = {}

    # Digits (0-9)
    if "digits" in json_data:
        for idx, grid in enumerate(json_data["digits"]):
            chars[str(idx)] = grid

    # Letters (A-Z, etc.)
    if "letters" in json_data:
        for char, grid in json_data["letters"].items():
            chars[char] = grid

    # Colon
    if "colon" in json_data:
        chars[":"] = json_data["colon"]

    # Icons (Mapped to Private Use Area starting at 0xE000)
    if "icons" in json_data:
        for idx, grid in enumerate(json_data["icons"]):
            chars[chr(ICON_START_CODE + idx)] = grid

    # Space (Hardcoded 3-column width, empty grid)
    space_rows = 7
    space_cols = 3
    chars[" "] = [[0] * space_cols for _ in range(space_rows)]

    # 2. Calculate dimensions
    unit = dot_size + dot_spacing
    total_width = 0
    max_height_pixels = 0
    char_meta = {}

    for char_key, grid in chars.items():
        rows = len(grid)
        cols = len(grid[0]) if rows > 0 else 0

        # Calculate pixel dimensions
        px_w = cols * unit
        px_h = rows * unit

        char_meta[char_key] = {
            "width": px_w,
            "height": px_h,
            "x": total_width,
            "grid": grid,
        }

        # Add 1px spacing between characters in the texture to prevent bleeding
        total_width += px_w + 1
        if px_h > max_height_pixels:
            max_height_pixels = px_h

    # Add vertical padding
    font_height_padding = 1
    final_height = max_height_pixels + (font_height_padding * 2)

    # 3. Create Image (RGBA, Transparent)
    img = Image.new("RGBA", (total_width, final_height), (255, 255, 255, 0))
    draw = ImageDraw.Draw(img)

    # 4. Draw and Generate FNT data
    fnt_output = []

    # FNT Header
    fnt_output.append(
        f'info face="{output_name}" size={max_height_pixels} bold=0 italic=0 '
        f'charset="" unicode=0 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1'
    )
    fnt_output.append(
        f"common lineHeight={final_height} base={max_height_pixels} "
        f"scaleW={total_width} scaleH={final_height} pages=1 packed=0"
    )
    fnt_output.append(f'page id=0 file="{output_name}.png"')
    fnt_output.append(f"chars count={len(chars)}")

    for char_key, meta in char_meta.items():
        start_x = meta["x"]
        char_w = meta["width"]
        char_h = meta["height"]
        grid = meta["grid"]

        rows = len(grid)
        cols = len(grid[0]) if rows > 0 else 0

        # Draw dots
        for r in range(rows):
            for c in range(cols):
                if grid[r][c] == 1:
                    x0 = start_x + c * unit
                    y0 = font_height_padding + r * unit
                    x1 = x0 + dot_size - 1
                    y1 = y0 + dot_size - 1

                    if shape == "square":
                        draw.rectangle([x0, y0, x1, y1], fill=(255, 255, 255, 255))
                    else:
                        draw.ellipse([x0, y0, x1, y1], fill=(255, 255, 255, 255))

        # FNT Character Line
        char_id = ord(char_key)
        # xadvance includes char_spacing to prevent characters from touching when rendered
        x_adv = char_w + char_spacing

        line = (
            f"char id={char_id} x={start_x} y={font_height_padding} "
            f"width={char_w} height={char_h} xoffset=0 yoffset=0 "
            f"xadvance={x_adv} page=0 chnl=15"
        )
        fnt_output.append(line)

    # 5. Save Files
    output_png_path = os.path.join(FONTS_DIR, f"{output_name}.png")
    output_fnt_path = os.path.join(FONTS_DIR, f"{output_name}.fnt")

    img.save(output_png_path)
    with open(output_fnt_path, "w", encoding="utf-8") as f:
        f.write("\n".join(fnt_output))

    print(f"Saved: {output_png_path} & {output_fnt_path}")


def main():
    if not os.path.exists(FONTS_DIR):
        os.makedirs(FONTS_DIR)
        print(f"Created directory: {FONTS_DIR}")

    try:
        with open(JSON_PATH, "r", encoding="utf-8") as f:
            data = json.load(f)

        # Large Fonts (7x7 dots)
        generate_font(
            data,
            "font_large_circle",
            dot_size=7,
            dot_spacing=2,
            char_spacing=7,
            shape="circle",
        )
        generate_font(
            data,
            "font_large_square",
            dot_size=7,
            dot_spacing=2,
            char_spacing=7,
            shape="square",
        )

        # Small Fonts (2x2 dots)
        generate_font(
            data,
            "font_small_circle",
            dot_size=2,
            dot_spacing=1,
            char_spacing=1,
            shape="circle",
        )
        generate_font(
            data,
            "font_small_square",
            dot_size=2,
            dot_spacing=1,
            char_spacing=1,
            shape="square",
        )

    except FileNotFoundError:
        print(f"Error: Could not find {JSON_PATH}")


if __name__ == "__main__":
    main()
