#!/usr/bin/env python3
"""Convert a 4x4 directional 48x64 RGBA atlas to embedded GS CT32 data.
Rows: front, back, left profile, right profile. Columns: four animation frames.
Input: assets/characters/player_walk_4dir.png (192x256).
"""
from pathlib import Path
import sys

SHEET_W, SHEET_H = 192, 256
TEXTURE_W, TEXTURE_H = 256, 256

def write_fallback(output: Path, reason: str) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(
        "/* Generated fallback: player sprite atlas unavailable. */\n"
        "#ifndef PLAYER_SPRITE_DATA_H\n#define PLAYER_SPRITE_DATA_H\n"
        "#define PLAYER_SPRITE_AVAILABLE 0\n"
        f"/* {reason.replace('*/', '* /')} */\n#endif\n",
        encoding="utf-8",
    )

def convert(source: Path, output: Path) -> None:
    try:
        from PIL import Image
    except ImportError as exc:
        raise RuntimeError("Pillow is required") from exc
    if not source.is_file():
        raise FileNotFoundError(f"Required player atlas missing: {source}")
    image = Image.open(source)
    if image.size != (SHEET_W, SHEET_H):
        raise ValueError(f"Expected {SHEET_W}x{SHEET_H}; got {image.width}x{image.height}")
    image = image.convert("RGBA")
    if image.getchannel("A").getextrema()[0] == 255:
        raise ValueError("Atlas must contain transparent pixels; checkerboard must be removed.")
    pixels = [(0, 0, 0, 0)] * (TEXTURE_W * TEXTURE_H)
    src = image.load()
    for y in range(SHEET_H):
        for x in range(SHEET_W):
            r, g, b, a = src[x, y]
            a = (a * 128 + 127) // 255
            pixels[y * TEXTURE_W + x] = (r, g, b, a)
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("w", encoding="utf-8") as f:
        f.write("/* Generated from player_walk_4dir.png. Do not edit. */\n")
        f.write("#ifndef PLAYER_SPRITE_DATA_H\n#define PLAYER_SPRITE_DATA_H\n")
        f.write("#include <tamtypes.h>\n#define PLAYER_SPRITE_AVAILABLE 1\n")
        f.write("static const u32 player_sprite_pixels[256 * 256] __attribute__((aligned(64))) = {\n")
        for y in range(TEXTURE_H):
            row = pixels[y * TEXTURE_W:(y + 1) * TEXTURE_W]
            f.write("    " + ", ".join(f"0x{a:02X}{b:02X}{g:02X}{r:02X}U" for r,g,b,a in row) + ",\n")
        f.write("};\n#endif\n")
    print(f"Embedded 4 directions x 4 frames into {TEXTURE_W}x{TEXTURE_H} CT32.")

def self_test(output: Path) -> None:
    from PIL import Image, ImageDraw
    output.parent.mkdir(parents=True, exist_ok=True)
    test = output.parent / "test_player_walk_4dir.png"
    image = Image.new("RGBA", (SHEET_W, SHEET_H), (0,0,0,0))
    draw = ImageDraw.Draw(image)
    for row in range(4):
        for col in range(4):
            x, y = col*48, row*64
            draw.rectangle((x+16,y+5,x+31,y+25),fill=(65+row*20,91,80,255))
            draw.rectangle((x+18,y+25,x+22,y+60),fill=(61,67,68,255))
            draw.rectangle((x+26,y+25,x+32,y+60),fill=(61,67,68,255))
    image.save(test)
    generated = output.parent / "self_test_player_sprite_data.h"
    convert(test, generated)
    data = generated.read_text(encoding="utf-8")
    if "#define PLAYER_SPRITE_AVAILABLE 1" not in data or "256 * 256" not in data:
        raise RuntimeError("Sprite converter self-test failed")
    test.unlink()
    generated.unlink()
    print("4-direction sprite converter self-test passed.")

if __name__ == "__main__":
    output = Path(sys.argv[2]) if len(sys.argv)>2 else Path("build/generated/player_sprite_data.h")
    if len(sys.argv)>1 and sys.argv[1] == "--self-test":
        self_test(output)
    else:
        source = Path(sys.argv[1]) if len(sys.argv)>1 else Path("assets/characters/player_walk_4dir.png")
        convert(source, output)
