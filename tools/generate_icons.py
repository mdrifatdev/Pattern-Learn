#!/usr/bin/env python3
"""Generate PatternLearn launcher icons.

Why this exists: the launcher icon PNG files are binary, so they are not
stored in the git repo (they are generated here instead). The GitHub
Actions build runs this script before `flutter build`, so a fresh checkout
always has the icons it needs.

Design: cobalt (#1D4ED8, the app primary colour) rounded square with a
white front-bodice (bodice block) outline drawn with PIL lines/polygon —
a simple bodice shape with a neck-curve suggestion, a centre line and a
waist line, so the icon reads as a pattern piece.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
COBALT = (29, 78, 216, 255)
WHITE = (255, 255, 255, 255)


def make_icon(size: int) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    radius = max(2, size // 5)
    draw.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=COBALT)

    # Front-bodice outline, in fractions of the icon size.
    # Shoulders at the top, a gentle neck curve between them,
    # sides tapering in to the waist, then flaring slightly to the hem.
    w = max(2, int(size * 0.045))  # line width
    neck_l = (size * 0.38, size * 0.20)
    neck_r = (size * 0.62, size * 0.20)
    shoulder_l = (size * 0.22, size * 0.24)
    shoulder_r = (size * 0.78, size * 0.24)
    arm_l = (size * 0.16, size * 0.46)
    arm_r = (size * 0.84, size * 0.46)
    waist_l = (size * 0.26, size * 0.64)
    waist_r = (size * 0.74, size * 0.64)
    hem_l = (size * 0.22, size * 0.82)
    hem_r = (size * 0.78, size * 0.82)

    # Neck curve suggestion: short arc between the two neck points.
    draw.arc(
        [neck_l[0] - size * 0.02, size * 0.10, neck_r[0] + size * 0.02, size * 0.32],
        start=15,
        end=165,
        fill=WHITE,
        width=w,
    )
    # Bodice outline: neck -> shoulder -> armhole -> waist -> hem -> waist
    # -> armhole -> shoulder -> neck.
    outline = [
        neck_l,
        shoulder_l,
        arm_l,
        waist_l,
        hem_l,
        hem_r,
        waist_r,
        arm_r,
        shoulder_r,
        neck_r,
    ]
    draw.line(outline + [neck_l], fill=WHITE, width=w, joint="curve")
    # Centre front line (grainline suggestion) and waist line.
    draw.line(
        [(size * 0.50, size * 0.30), (size * 0.50, size * 0.82)],
        fill=WHITE,
        width=max(1, w // 2),
    )
    draw.line([waist_l, waist_r], fill=WHITE, width=max(1, w // 2))
    # Small dart marks at the waist.
    draw.line(
        [(size * 0.38, size * 0.64), (size * 0.38, size * 0.74)],
        fill=WHITE,
        width=max(1, w // 2),
    )
    draw.line(
        [(size * 0.62, size * 0.64), (size * 0.62, size * 0.74)],
        fill=WHITE,
        width=max(1, w // 2),
    )
    return img


def save(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, format="PNG")
    print(f"wrote {path.relative_to(ROOT)} {img.size}")


def main() -> None:
    targets: list[tuple[int, Path]] = []

    # Android launcher icons.
    android = ROOT / "android/app/src/main/res"
    for folder, px in [
        ("mipmap-mdpi", 48),
        ("mipmap-hdpi", 72),
        ("mipmap-xhdpi", 96),
        ("mipmap-xxhdpi", 144),
        ("mipmap-xxxhdpi", 192),
    ]:
        targets.append((px, android / folder / "ic_launcher.png"))

    for px, path in targets:
        save(make_icon(px), path)

    print(f"Done: generated {len(targets)} icon files.")


if __name__ == "__main__":
    main()
