#!/usr/bin/env python3
"""Convert the 5-frame 48x64 RGBA player sheet into an embedded GS CT32 header.

Expected source: assets/characters/player_walk.png (240x64 RGBA).
The output is a 256x64 CT32 texture; the final 16 columns are transparent padding.
"""
from pathlib import Path
import sys

SHEET_W, SHEET_H = 240, 64
TEXTURE_W, TEXTURE_H = 256, 64


def write_fallback(output: Path, reason: str) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(
        "/* Generated: no usable player sheet supplied yet. */\n"
        "#ifndef PLAYER_SPRITE_DATA_H\n#define PLAYER_SPRITE_DATA_H\n"
        "#define PLAYER_SPRITE_AVAILABLE 0\n"
        f"/* {reason.replace('*/', '* /')} */\n"
        "#endif\n",
        encoding="utf-8",
    )


def convert(source: Path, output: Path) -> None:
    try:
        from PIL import Image
    except ImportError as exc:
        raise RuntimeError("Pillow is required: install python3 and py3-pillow") from exc

    if not source.is_file():
        write_fallback(output, "Source PNG is missing; runtime keeps the original paper-doll renderer.")
        print(f"WARNING: {source} not found; compiling with the existing fallback character.")
        return

    image = Image.open(source)
    if image.size != (SHEET_W, SHEET_H):
        raise ValueError(
            f"{source} must be exactly {SHEET_W}x{SHEET_H}; got {image.width}x{image.height}"
        )
    image = image.convert("RGBA")
    if image.getchannel("A").getextrema()[0] == 255:
        raise ValueError("Sprite sheet has no transparent pixels; remove the background before import.")

    pixels = [(0, 0, 0, 0)] * (TEXTURE_W * TEXTURE_H)
    source_pixels = image.load()
    for y in range(SHEET_H):
        for x in range(SHEET_W):
            r, g, b, a = source_pixels[x, y]
            # GS CT32 stores 7-bit alpha in the high byte (0..128).
            a = (a * 128 + 127) // 255
            pixels[y * TEXTURE_W + x] = (r, g, b, a)

    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("w", encoding="utf-8") as f:
        f.write("/* Generated from assets/characters/player_walk.png. Do not edit. */\n")
        f.write("#ifndef PLAYER_SPRITE_DATA_H\n#define PLAYER_SPRITE_DATA_H\n")
        f.write("#include <tamtypes.h>\n#define PLAYER_SPRITE_AVAILABLE 1\n")
        f.write("static const u32 player_sprite_pixels[256 * 64] __attribute__((aligned(64))) = {\n")
        for y in range(TEXTURE_H):
            row = pixels[y * TEXTURE_W:(y + 1) * TEXTURE_W]
            values = []
            for r, g, b, a in row:
                values.append(f"0x{a:02X}{b:02X}{g:02X}{r:02X}U")
            f.write("    " + ", ".join(values) + ",\n")
        f.write("};\n#endif\n")
    print(f"Embedded {source}: 5 frames, {TEXTURE_W}x{TEXTURE_H} CT32 ({TEXTURE_W * TEXTURE_H * 4} bytes).")


def self_test(output: Path) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    try:
        from PIL import Image, ImageDraw
    except ImportError as exc:
        raise RuntimeError("Pillow is required for self-test") from exc
    test = output.parent / "test_player_walk.png"
    image = Image.new("RGBA", (SHEET_W, SHEET_H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    for frame in range(5):
        x = frame * 48
        draw.rectangle((x + 16, 8, x + 31, 32), fill=(65, 91, 80, 255))
        draw.rectangle((x + 18, 2, x + 29, 12), fill=(67, 54, 43, 255))
        draw.rectangle((x + 15, 32, x + 21, 59), fill=(61, 67, 68, 255))
        draw.rectangle((x + 26, 32, x + 32, 59), fill=(61, 67, 68, 255))
    image.save(test)
    generated = output.parent / "self_test_player_sprite_data.h"
    convert(test, generated)
    text = generated.read_text(encoding="utf-8")
    if "#define PLAYER_SPRITE_AVAILABLE 1" not in text or "player_sprite_pixels" not in text:
        raise RuntimeError("Sprite converter self-test failed")
    test.unlink()
    generated.unlink()
    print("Sprite converter self-test passed.")


if __name__ == "__main__":
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("build/generated/player_sprite_data.h")
    if len(sys.argv) > 1 and sys.argv[1] == "--self-test":
        self_test(out)
    else:
        src = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/characters/player_walk.png")
        convert(src, out)
