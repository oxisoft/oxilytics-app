#!/usr/bin/env python3
"""Regenerate every platform's app icon and launch mark from the SVG masters in branding/.

branding/oxilytics-icon.svg            full-bleed 1024x1024 icon (ink background)
branding/oxilytics-icon-foreground.svg Android adaptive foreground and launch mark, transparent

The SVGs are rendered with headless Chromium (chromium-browser, chromium or
google-chrome on PATH, or $CHROME), then resized with Pillow.
Run from anywhere: python3 scripts/gen-icons.py
"""
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
BRAND = ROOT / "branding"


def chrome():
    for name in (os.environ.get("CHROME"), "chromium-browser", "chromium", "google-chrome"):
        path = shutil.which(name) if name else None
        if path:
            return path
    raise SystemExit("gen-icons: no Chromium found; set $CHROME")


def render(svg, out, size=1024):
    """Render an SVG to a size x size PNG, keeping transparency."""
    subprocess.run(
        [chrome(), "--headless=new", "--disable-gpu", "--hide-scrollbars",
         "--default-background-color=00000000", f"--window-size={size},{size}",
         f"--screenshot={out}", svg.resolve().as_uri()],
        check=True, capture_output=True)
    return Image.open(out).convert("RGBA")


def rounded_tile(img, size=1024, inset=100, radius_ratio=0.2237, shadow=True):
    """Rounded square with transparent margin, for desktops that do not mask icons."""
    t = size - 2 * inset
    tile = img.resize((t, t), Image.Resampling.LANCZOS).convert("RGBA")
    s = 4
    mask = Image.new("L", (t * s, t * s), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, t * s - 1, t * s - 1), radius=int(t * radius_ratio * s), fill=255)
    mask = mask.resize((t, t), Image.Resampling.LANCZOS)
    tile.putalpha(mask)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    if shadow:
        sh = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        sm = Image.new("L", (size, size), 0)
        sm.paste(mask, (inset, inset + size // 80))
        sh.putalpha(sm.point(lambda v: v * 0.35).filter(ImageFilter.GaussianBlur(size / 60)))
        out = Image.alpha_composite(out, sh)
    out.alpha_composite(tile, (inset, inset))
    return out


def save(im, path, size=None, mode=None):
    path.parent.mkdir(parents=True, exist_ok=True)
    if size:
        im = im.resize((size, size), Image.Resampling.LANCZOS)
    if mode:
        im = im.convert(mode)
    im.save(path, optimize=True)


def main():
    with tempfile.TemporaryDirectory() as tmp:
        icon = render(BRAND / "oxilytics-icon.svg", Path(tmp) / "icon.png").convert("RGB")
        fg = render(BRAND / "oxilytics-icon-foreground.svg", Path(tmp) / "fg.png")

    save(icon, BRAND / "oxilytics-icon-1024.png")
    save(icon, BRAND / "play-store-512.png", 512)

    # iOS: full-bleed, no alpha; the system masks the corners.
    ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for pts, scales in {20: (1, 2, 3), 29: (1, 2, 3), 40: (1, 2, 3), 60: (2, 3),
                        76: (1, 2), 83.5: (2,), 1024: (1,)}.items():
        for s in scales:
            save(icon, ios / f"Icon-App-{pts:g}x{pts:g}@{s}x.png", round(pts * s))

    # iOS launch screen: the rounded icon tile (120 pt) on the theme background colour.
    launch = rounded_tile(icon, inset=0, shadow=False)
    li = ROOT / "ios/Runner/Assets.xcassets/LaunchImage.imageset"
    for s, name in ((1, "LaunchImage.png"), (2, "LaunchImage@2x.png"), (3, "LaunchImage@3x.png")):
        save(launch, li / name, 120 * s)

    # Android: adaptive icon = ink colour (values/ic_launcher_background.xml) + transparent
    # foreground + monochrome; legacy ic_launcher.png for old launchers.
    res = ROOT / "android/app/src/main/res"
    mono = Image.new("RGBA", fg.size, (255, 255, 255, 0))
    mono.putalpha(fg.getchannel("A"))
    for d, scale in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        save(icon, res / f"mipmap-{d}/ic_launcher.png", int(48 * scale))
        save(fg, res / f"mipmap-{d}/ic_launcher_foreground.png", int(108 * scale))
        save(mono, res / f"mipmap-{d}/ic_launcher_monochrome.png", int(108 * scale))
        # Pre-Android-12 launch mark: the rounded tile at 112 dp.
        save(launch, res / f"drawable-{d}/launch_mark.png", int(112 * scale))

    # macOS: Big Sur style tile, 824/1024 with shadow (macOS does not mask).
    tile = rounded_tile(icon)
    mac = ROOT / "macos/Runner/Assets.xcassets/AppIcon.appiconset"
    for s in (16, 32, 64, 128, 256, 512, 1024):
        save(tile, mac / f"app_icon_{s}.png", s)

    # Windows: tighter rounded tile, no shadow, multi-size .ico.
    win = rounded_tile(icon, size=256, inset=8, radius_ratio=0.18, shadow=False)
    win.save(ROOT / "windows/runner/resources/app_icon.ico",
             sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])

    # Web: favicon, PWA icons (maskable = full bleed).
    web = ROOT / "web"
    save(rounded_tile(icon, size=64, inset=2, shadow=False), web / "favicon.png", 32)
    for s in (192, 512):
        save(rounded_tile(icon, inset=0, shadow=False), web / f"icons/Icon-{s}.png", s)
        save(icon, web / f"icons/Icon-maskable-{s}.png", s)


if __name__ == "__main__":
    main()
