# -*- coding: utf-8 -*-
"""Snap each frame's card edge to a blank row of its own capture.

The frame's card is a window on a capture that is taller than the canvas can
hold, so every frame ends on an interior row of the capture. If that row is not
blank, the crop slices a text row - the defect section 15 names. This measures,
per frame and per language, where the card edge currently lands and moves it to
the nearest blank row, refusing a move that would leave the band at or over 25%.

    python3 snap_bottom.py --profile apple --langs en,ar

Prints one line per frame: the current row, the row it should be, and the band
each produces. It changes nothing: the numbers go into set_config by hand, which
is the record of what was chosen.
"""
import argparse, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import set_config as cfg
import canvas2
import render
from PIL import Image

BAND_MAX = 0.25


def phone_top(html):
    """The card's top on the canvas, read from the frame's own html."""
    pr = canvas2.PROFILES[html[0]]
    for m in re.finditer(r"top:(\d+)px", html[1]):
        v = int(m.group(1))
        if pr["cap_lo"] - 1 <= v <= pr["cap_hi"] + 1:
            return v
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", default="apple")
    ap.add_argument("--langs", default="en,ar")
    ap.add_argument("--out", default="store/screenshots")
    args = ap.parse_args()

    frames = {"apple": cfg.APPLE, "ipad": getattr(cfg, "IPAD", []),
              "play": cfg.PLAY}[args.profile]
    outdir = {"apple": "app-store", "ipad": "app-store-ipad",
              "play": "google-play"}[args.profile]
    render.ROOT = os.path.abspath('.')
    pr = canvas2.PROFILES[args.profile]
    H, W = pr["H"], pr["W"]
    scale = pr["phone_w"] / 396.0 * 396.0 / {"apple": 1170, "ipad": 2064, "play": 1080}[args.profile]

    for i, spec in enumerate(frames, start=1):
        cap = spec[0]
        for lang in args.langs.split(","):
            hp = os.path.join(args.out, outdir, lang, "%02d.html" % i)
            if not os.path.exists(hp):
                print("%-22s %s  no html" % (cap, lang)); continue
            top = phone_top((args.profile, open(hp, encoding="utf-8").read()))
            if top is None:
                print("%-22s %s  no card top" % (cap, lang)); continue
            src = render.capture_path(cap, lang, args.profile)
            im = Image.open(src)
            blank = render.blank_rows(im)
            bottom = spec[5][0] if lang == "en" else spec[5][1]
            row = spec[1][0] if lang == "en" else spec[1][1]
            at = int(row + (bottom - top) / scale)
            at = min(at, len(blank) - 1)
            if blank[at]:
                print("%-22s %s  row %d blank, band %.1f%%  ok"
                      % (cap, lang, at, 100.0 * (H - bottom) / H)); continue
            best = None
            for cand in range(at, len(blank)):
                if blank[cand]:
                    best = cand; break
            up = None
            for cand in range(at, -1, -1):
                if blank[cand]:
                    up = cand; break
            pick, why = None, ""
            if best is not None:
                b = top + (best - row) * scale
                band = (H - b) / H
                if 0 <= band < BAND_MAX:
                    pick = (best, b); why = "down"
            if pick is None and up is not None:
                b = top + (up - row) * scale
                band = (H - b) / H
                if 0 <= band < BAND_MAX:
                    pick = (up, b); why = "up"
            if pick is None:
                print("%-22s %s  row %d sliced, NO blank row keeps the band under 25%% - frame cannot ship"
                      % (cap, lang, at)); continue
            print("%-22s %s  row %d sliced -> %d (%s), bottom %d, band %.1f%%"
                  % (cap, lang, at, pick[0], why, round(pick[1]), 100.0 * (H - pick[1]) / H))


if __name__ == "__main__":
    main()
