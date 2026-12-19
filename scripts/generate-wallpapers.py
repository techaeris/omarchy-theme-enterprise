#!/usr/bin/env python3
"""Generate native 2880x1800 (16:10) TNG LCARS-framed WebP wallpapers for
"ENTERPRISE: LCARS Edition" (`enterprise`) Omarchy 4.6+ theme.

Architecture:
  - Strict aspect-ratio containment: zero cropping, stretching, or distortion of
    any original starship artwork (exact 16:9 containment inside 2880x1800).
  - Deep Space Black (#06070a) backdrop fading cleanly to pure #06070a along the
    outer perimeter for seamless multi-monitor edge extension via
    scripts/adapt-wallpapers.sh.
  - Authentic TNG LCARS outer-frame overlays: supersampled smooth rounded elbow
    bars on the left and bottom (plus subtle upper-left elbow cap) in LCARS
    amber-gold (#ff9933), peach-tan (#ff9966), periwinkle (#9999ff), lavender
    (#cc99cc), and ice cyan (#88ccff).
  - Bottom-rail LCARS metadata strip displaying each vessel's registry, captain,
    and plate index (e.g. `U.S.S. ENTERPRISE NCC-1701-D // CAPTAIN JEAN-LUC PICARD`
    and `PLATE 01 // ENTERPRISE: LCARS EDITION`).
  - Output: crisp WebP (-quality 82, stripped EXIF/ICC metadata) plus README
    preview thumbnails in assets/.

Usage:
  uv run --with pillow --with numpy python3 scripts/generate-wallpapers.py \
      --source-dir "$HOME/Pictures/Star Trek Theme" \
      --output-dir backgrounds \
      --assets-dir assets
"""

from __future__ import annotations

import argparse
import concurrent.futures
import subprocess
from dataclasses import dataclass
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

WIDTH = 2880
HEIGHT = 1800
WEBP_QUALITY = 82

# ENTERPRISE: LCARS Edition Palette
BG_DEEP_SPACE = (6, 7, 10)        # #06070a Deep Space Black
BG_CONSOLE = (12, 14, 20)         # #0c0e14 Console Panel
SLATE_SURFACE = (26, 29, 40)      # #1a1d28 Starship Slate
LCARS_PLUM = (51, 43, 64)         # #332b40 LCARS Plum
BRIDGE_WHITE = (216, 220, 230)    # #d8dce6 Bridge White
STARLIGHT = (242, 244, 250)       # #f2f4fa Starlight White
SENSOR_GRAY = (122, 130, 150)     # #7a8296 Sensor Gray
AMBER_GOLD = (255, 153, 51)       # #ff9933 Amber-Gold
BRIGHT_AMBER = (255, 187, 102)    # #ffbb66 Bright Amber-Gold
PEACH_TAN = (255, 153, 102)       # #ff9966 Peach-Tan
PERIWINKLE = (153, 153, 255)      # #9999ff Periwinkle
LAVENDER = (204, 153, 204)        # #cc99cc Lavender
ICE_CYAN = (136, 204, 255)        # #88ccff Ice Cyan
SYSTEMS_GREEN = (153, 204, 102)   # #99cc66 Systems Green


@dataclass(frozen=True)
class StarshipPlate:
    plate_num: int
    source_name: str
    slug: str
    vessel: str
    captain: str
    ship_class: str
    era_code: str
    registry_short: str


PLATES: list[StarshipPlate] = [
    StarshipPlate(
        plate_num=1,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (4).jpeg",
        slug="uss-enterprise-ncc-1701-d",
        vessel="U.S.S. ENTERPRISE NCC-1701-D",
        captain="CAPTAIN JEAN-LUC PICARD",
        ship_class="Galaxy-Class Explorer",
        era_code="2363-2371",
        registry_short="1701-D",
    ),
    StarshipPlate(
        plate_num=2,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (9).jpeg",
        slug="enterprise-nx-01",
        vessel="ENTERPRISE NX-01",
        captain="CAPTAIN JONATHAN ARCHER",
        ship_class="NX-Class Starfleet Pioneer",
        era_code="2151-2161",
        registry_short="NX-01",
    ),
    StarshipPlate(
        plate_num=3,
        source_name="Gemini_Generated_Image_780262fcd1d7587e.jpeg",
        slug="uss-enterprise-ncc-1701",
        vessel="U.S.S. ENTERPRISE NCC-1701",
        captain="CAPTAIN JAMES T. KIRK",
        ship_class="Constitution-Class Heavy Cruiser",
        era_code="2245-2270",
        registry_short="1701",
    ),
    StarshipPlate(
        plate_num=4,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (1).jpeg",
        slug="uss-enterprise-ncc-1701-a",
        vessel="U.S.S. ENTERPRISE NCC-1701-A",
        captain="CAPTAIN JAMES T. KIRK",
        ship_class="Constitution-Class Refit",
        era_code="2286-2293",
        registry_short="1701-A",
    ),
    StarshipPlate(
        plate_num=5,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (2).jpeg",
        slug="uss-enterprise-ncc-1701-b",
        vessel="U.S.S. ENTERPRISE NCC-1701-B",
        captain="CAPTAIN JOHN HARRIMAN",
        ship_class="Excelsior-Class Refit",
        era_code="2293-2329",
        registry_short="1701-B",
    ),
    StarshipPlate(
        plate_num=6,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (3).jpeg",
        slug="uss-enterprise-ncc-1701-c",
        vessel="U.S.S. ENTERPRISE NCC-1701-C",
        captain="CAPTAIN RACHEL GARRETT",
        ship_class="Ambassador-Class Cruiser",
        era_code="2332-2344",
        registry_short="1701-C",
    ),
    StarshipPlate(
        plate_num=7,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (5).jpeg",
        slug="uss-enterprise-ncc-1701-e",
        vessel="U.S.S. ENTERPRISE NCC-1701-E",
        captain="CAPTAIN JEAN-LUC PICARD",
        ship_class="Sovereign-Class Explorer",
        era_code="2372-2385",
        registry_short="1701-E",
    ),
    StarshipPlate(
        plate_num=8,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (6).jpeg",
        slug="uss-enterprise-ncc-1701-f",
        vessel="U.S.S. ENTERPRISE NCC-1701-F",
        captain="CAPTAIN VA'KEL SHON / ADMIRAL SHELBY",
        ship_class="Odyssey-Class Star Cruiser",
        era_code="2386-2401",
        registry_short="1701-F",
    ),
    StarshipPlate(
        plate_num=9,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (7).jpeg",
        slug="uss-enterprise-ncc-1701-g",
        vessel="U.S.S. ENTERPRISE NCC-1701-G",
        captain="CAPTAIN SEVEN OF NINE",
        ship_class="Constitution III-Class Explorer",
        era_code="2402+",
        registry_short="1701-G",
    ),
    StarshipPlate(
        plate_num=10,
        source_name="Gemini_Generated_Image_780262fcd1d7587e (8).jpeg",
        slug="uss-enterprise-ncc-1701-j",
        vessel="U.S.S. ENTERPRISE NCC-1701-J",
        captain="26TH CENTURY STARFLEET",
        ship_class="Universe-Class Deep Space Vessel",
        era_code="2550s",
        registry_short="1701-J",
    ),
    StarshipPlate(
        plate_num=11,
        source_name="Gemini_Generated_Image_becfafbc80cbdcde.jpeg",
        slug="enterprise-fleet-generations",
        vessel="ENTERPRISE FLEET ENSEMBLE",
        captain="ALL GENERATIONS",
        ship_class="Starfleet Flagship Lineage",
        era_code="NX-01 — 1701-J",
        registry_short="FLEET",
    ),
]


def find_font(candidates: list[str], size: int) -> ImageFont.FreeTypeFont:
    for pattern in candidates:
        try:
            out = subprocess.check_output(
                ["fc-match", "-f", "%{file}", pattern],
                stderr=subprocess.DEVNULL,
                text=True,
            ).strip()
            if out and Path(out).is_file():
                return ImageFont.truetype(out, size=size)
        except Exception:
            continue
    return ImageFont.load_default()


def draw_lcars_elbow_bottom_left(
    draw: ImageDraw.ImageDraw,
    x0: int,
    y_top: int,
    x_right: int,
    y_bottom: int,
    stem_w: int,
    rail_h: int,
    outer_r: int,
    inner_r: int,
    fill: tuple[int, int, int],
    bg: tuple[int, int, int],
) -> None:
    """Draw an authentic TNG LCARS bottom-left sweeping L-elbow with smooth outer
    and inner concave fillets."""
    # 1. Outer bounding rounded rectangle along bottom-left corner
    # Vertical stem portion
    draw.rectangle([x0, y_top, x0 + stem_w, y_bottom - outer_r], fill=fill)
    # Bottom-left rounded outer corner
    draw.pieslice(
        [x0, y_bottom - 2 * outer_r, x0 + 2 * outer_r, y_bottom],
        start=90,
        end=180,
        fill=fill,
    )
    # Fill bridge between stem and horizontal rail
    draw.rectangle([x0 + outer_r, y_bottom - rail_h - inner_r, x0 + stem_w + inner_r, y_bottom], fill=fill)
    draw.rectangle([x0, y_bottom - outer_r, x0 + stem_w, y_bottom - outer_r + max(0, outer_r - rail_h)], fill=fill)
    # Fill the corner wedge solidly before carving the inner concave arc
    draw.rectangle([x0 + outer_r, y_bottom - outer_r, x0 + stem_w + inner_r, y_bottom], fill=fill)
    # Horizontal rail arm
    draw.rectangle([x0 + outer_r, y_bottom - rail_h, x_right, y_bottom], fill=fill)
    # 2. Carve the smooth concave inner corner fillet with background color
    cx = x0 + stem_w
    cy = y_bottom - rail_h
    draw.rectangle([cx, y_top, x_right, cy - inner_r], fill=bg)
    draw.rectangle([cx + inner_r, cy - inner_r, x_right, cy], fill=bg)
    draw.pieslice(
        [cx, cy - 2 * inner_r, cx + 2 * inner_r, cy],
        start=90,
        end=180,
        fill=bg,
    )


def draw_lcars_elbow_top_left(
    draw: ImageDraw.ImageDraw,
    x0: int,
    y_top: int,
    x_right: int,
    y_bottom: int,
    stem_w: int,
    rail_h: int,
    outer_r: int,
    inner_r: int,
    fill: tuple[int, int, int],
    bg: tuple[int, int, int],
) -> None:
    """Draw an authentic TNG LCARS top-left sweeping L-elbow."""
    # Vertical stem portion
    draw.rectangle([x0, y_top + outer_r, x0 + stem_w, y_bottom], fill=fill)
    # Top-left rounded outer corner
    draw.pieslice(
        [x0, y_top, x0 + 2 * outer_r, y_top + 2 * outer_r],
        start=180,
        end=270,
        fill=fill,
    )
    # Corner solid block before carving inner concave arc
    draw.rectangle([x0 + outer_r, y_top, x0 + stem_w + inner_r, y_top + max(outer_r, rail_h + inner_r)], fill=fill)
    # Horizontal top rail arm
    draw.rectangle([x0 + outer_r, y_top, x_right, y_top + rail_h], fill=fill)
    # Carve concave inner fillet
    cx = x0 + stem_w
    cy = y_top + rail_h
    draw.rectangle([cx, cy + inner_r, x_right, y_bottom], fill=bg)
    draw.rectangle([cx + inner_r, cy, x_right, cy + inner_r], fill=bg)
    draw.pieslice(
        [cx, cy, cx + 2 * inner_r, cy + 2 * inner_r],
        start=180,
        end=270,
        fill=bg,
    )


def draw_pill_right(
    draw: ImageDraw.ImageDraw,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    fill: tuple[int, int, int],
) -> None:
    """Draw a bar with flat left edge and semicircular pill right endcap."""
    h = y1 - y0
    r = h // 2
    draw.rectangle([x0, y0, x1 - r, y1], fill=fill)
    draw.pieslice([x1 - 2 * r, y0, x1, y1], start=270, end=90, fill=fill)


def render_lcars_overlay(plate: StarshipPlate) -> Image.Image:
    """Render the LCARS outer frame at 2x resolution and downsample with LANCZOS
    for razor-sharp anti-aliased elbow curves and typography."""
    S = 2
    W, H = WIDTH * S, HEIGHT * S
    layer = Image.new("RGB", (W, H), BG_DEEP_SPACE)
    draw = ImageDraw.Draw(layer)

    # Outer pure #06070a safety perimeter (for seamless multi-monitor extension)
    # Left column: x = 38..146 (108px wide)
    # Top rail:    y = 48..74 (26px tall, cleanly clears 28px Omarchy bar!)
    # Bottom rail: y = 1712..1756 (44px tall)
    # Artwork box: x = 168..2824 (2656px wide), y = 96..1590 (1494px tall, exact 16:9!)
    # Wait: 1590..1712 is 122px? Let's make bottom rail y = 1684..1732 (48px) and
    # artwork y = 94..1588, or y = 104..1598 with bottom rail y = 1624..1748 (elbow)
    # and bottom rail horizontal bar y = 1702..1748 (46px) — wait let's check the gap
    # between artwork bottom (1598) and bottom rail top (1702): 104px. Even better:
    # Let artwork be 2656x1494 at x=176..2832, y=132..1626!
    # Check:
    # - Top pure margin: 0..48 (48px)
    # - Top LCARS rail: y = 48..76 (28px tall)
    # - Sub-header thin space: 76..112 (36px — right below top bar, holds subtle header readout!)
    # - Artwork box: y = 112..1606 (1494px tall, x = 176..2832, 2656px wide — exact 16:9!)
    # - Gap below artwork: 1606..1648 (42px — clean breathing room!)
    # - Bottom LCARS rail bar: y = 1696..1746 (50px tall), with the sweeping elbow
    #   curve rising cleanly on the left side from y = 1612..1746!
    # - Wait: let's put the bottom LCARS rail right at y = 1692..1742 (50px tall) and
    #   artwork at y = 116..1610 (1494px tall) — gap between artwork and bottom rail
    #   is 82px, OR even snugger: artwork at y = 128..1622 (1494px tall), gap 1622..1660 (38px),
    #   and bottom LCARS rail at y = 1660..1712 (52px tall)? Wait: then bottom pure margin
    #   is 88px. Let's balance top & bottom beautifully:
    #   - Top pure margin: 0..50 (50px)
    #   - Top LCARS rail: y = 50..78 (28px)
    #   - Gap: 78..104 (26px)
    #   - Artwork: y = 104..1598 (1494px, 2656w, x = 176..2832)
    #   - Gap: 1598..1632 (34px)
    #   - Secondary thin LCARS telemetry accent rule: y = 1632..1640 (8px subtle Slate/Plum divider)
    #   - Bottom LCARS metadata + rail band: y = 1656..1714? Wait: why not make the
    #     artwork 2672 x 1503 (exact 16:9!) at x = 164..2836, y = 104..1607!
    #     - Top pure margin: 0..48 (48px)
    #     - Top LCARS rail: y = 48..76 (28px)
    #     - Gap: 76..104 (28px)
    #     - Artwork: y = 104..1607 (1503px tall, x = 164..2836, 2672px wide!)
    #     - Gap: 1607..1642 (35px)
    #     - Bottom LCARS horizontal rail: y = 1696..1748 (52px) + metadata strip right
    #       in the open bay at y = 1696..1748 (inline in the LCARS rail!) AND a crisp
    #       2px inner bezel around the artwork!
    #   Wait: between 1607 and 1696 is 89px; if we instead put artwork at y = 130..1633 (1503px),
    #   then:
    #     - Top pure margin: 0..50 (50px)
    #     - Top LCARS rail: y = 50..78 (28px)
    #     - Gap / subtle top bezel: 78..130 (52px — nicely frames the top elbow inner curve!)
    #     - Artwork: y = 130..1633 (1503px)
    #     - Gap: 1633..1688 (55px — symmetrically frames the bottom elbow inner curve!)
    #     - Bottom LCARS horizontal rail: y = 1688..1742 (54px)
    #     - Bottom pure margin: 1742..1800 (58px)
    #   OH!! SYMMETRY!! 50px top margin / 58px bottom margin, 52px top elbow breathing room / 55px bottom elbow breathing room, exact 16:9 artwork (2672x1503), zero distortion, and both elbows have generous, authentic TNG sweeping curves!

    x_col = 36 * S
    stem_w = 108 * S  # left LCARS column: 36..144
    gap = 10 * S

    # 1. Top-left LCARS sweeping elbow (Amber-Gold #ff9933)
    draw_lcars_elbow_top_left(
        draw=draw,
        x0=x_col,
        y_top=50 * S,
        x_right=330 * S,
        y_bottom=190 * S,
        stem_w=stem_w,
        rail_h=28 * S,
        outer_r=52 * S,
        inner_r=30 * S,
        fill=AMBER_GOLD,
        bg=BG_DEEP_SPACE,
    )

    # Top horizontal rail segments (y = 50..78)
    y_t0, y_t1 = 50 * S, 78 * S
    draw.rectangle([342 * S, y_t0, 560 * S, y_t1], fill=PEACH_TAN)
    draw.rectangle([572 * S, y_t0, 710 * S, y_t1], fill=PERIWINKLE)
    draw.rectangle([722 * S, y_t0, 770 * S, y_t1], fill=LAVENDER)
    # Right-side top LCARS accent line + endcap
    draw.rectangle([2260 * S, y_t0, 2490 * S, y_t1], fill=PERIWINKLE)
    draw.rectangle([2502 * S, y_t0, 2670 * S, y_t1], fill=LAVENDER)
    draw_pill_right(draw, 2682 * S, y_t0, 2836 * S, y_t1, AMBER_GOLD)

    # 2. Left LCARS vertical button column (x = 36..144, y = 200..1542)
    left_blocks = [
        (200, 340, PERIWINKLE, "47-1701"),
        (350, 535, LAVENDER, "LCARS 4.6"),
        (545, 795, PEACH_TAN, plate.registry_short),
        (805, 920, ICE_CYAN, "WARP-OK"),
        (930, 1185, AMBER_GOLD, f"PLT-{plate.plate_num:02d}"),
        (1195, 1365, PERIWINKLE, "SYS-NOM"),
        (1375, 1545, LAVENDER, "BRIDGE"),
    ]

    font_side = find_font(
        ["Bahnschrift:style=Bold Condensed", "Tw Cen MT Condensed:style=Bold", "Arial Narrow:style=Bold", "Adwaita Sans:style=Bold"],
        size=18 * S,
    )
    for y0, y1, color, label in left_blocks:
        draw.rectangle([x_col, y0 * S, x_col + stem_w, y1 * S], fill=color)
        # Right-aligned bottom LCARS label in deep space black inside each block
        bbox = draw.textbbox((0, 0), label, font=font_side)
        tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
        tx = x_col + stem_w - tw - 12 * S
        ty = y1 * S - th - 12 * S
        draw.text((tx, ty), label, font=font_side, fill=BG_DEEP_SPACE)

    # 3. Bottom-left LCARS sweeping elbow (Amber-Gold #ff9933)
    draw_lcars_elbow_bottom_left(
        draw=draw,
        x0=x_col,
        y_top=1555 * S,
        x_right=250 * S,
        y_bottom=1742 * S,
        stem_w=stem_w,
        rail_h=54 * S,
        outer_r=54 * S,
        inner_r=30 * S,
        fill=AMBER_GOLD,
        bg=BG_DEEP_SPACE,
    )

    # Bottom horizontal LCARS rail segments (y = 1688..1742, 54px tall)
    y_b0, y_b1 = 1688 * S, 1742 * S
    draw.rectangle([262 * S, y_b0, 326 * S, y_b1], fill=PEACH_TAN)

    # Fonts for bottom-rail metadata and top-rail status
    font_rail_bold = find_font(
        ["Bahnschrift:style=Bold Condensed", "Tw Cen MT Condensed:style=Bold", "Arial Narrow:style=Bold", "Adwaita Sans:style=Bold"],
        size=34 * S,
    )
    font_rail_reg = find_font(
        ["Bahnschrift:style=SemiBold Condensed", "Tw Cen MT Condensed", "Arial Narrow:style=Bold", "Adwaita Sans"],
        size=31 * S,
    )
    font_top_tag = find_font(
        ["Bahnschrift:style=Bold Condensed", "Tw Cen MT Condensed:style=Bold", "Arial Narrow:style=Bold", "Adwaita Mono:style=Bold"],
        size=22 * S,
    )

    # Top-rail subtle telemetry label in the open gap between x=790 and x=2240
    top_left_txt = f"STARFLEET ARCHIVE // {plate.ship_class.upper()} // ERA {plate.era_code}"
    bbox_tl = draw.textbbox((0, 0), top_left_txt, font=font_top_tag)
    th_tl = bbox_tl[3] - bbox_tl[1]
    draw.text(
        (792 * S, y_t0 + ((y_t1 - y_t0) - th_tl) // 2 - bbox_tl[1]),
        top_left_txt,
        font=font_top_tag,
        fill=BRIGHT_AMBER,
    )

    top_right_txt = "LCARS ACCESS 47-1701"
    bbox_tr = draw.textbbox((0, 0), top_right_txt, font=font_top_tag)
    tw_tr, th_tr = bbox_tr[2] - bbox_tr[0], bbox_tr[3] - bbox_tr[1]
    draw.text(
        (2236 * S - tw_tr, y_t0 + ((y_t1 - y_t0) - th_tr) // 2 - bbox_tr[1]),
        top_right_txt,
        font=font_top_tag,
        fill=PERIWINKLE,
    )

    # Bottom-rail left text bay: `<VESSEL> // <CAPTAIN>`
    # Measure each piece so we can color them cleanly and dynamically size the middle LCARS pill bars!
    vessel_str = plate.vessel
    sep_str = "  //  "
    captain_str = plate.captain

    x_cursor = 348 * S
    mid_y = (y_b0 + y_b1) // 2

    def draw_vcentered(x: int, text: str, font: ImageFont.FreeTypeFont, color: tuple[int, int, int]) -> int:
        bb = draw.textbbox((0, 0), text, font=font)
        tw = bb[2] - bb[0]
        th = bb[3] - bb[1]
        draw.text((x, mid_y - th // 2 - bb[1]), text, font=font, fill=color)
        return x + tw

    x_cursor = draw_vcentered(x_cursor, vessel_str, font_rail_bold, AMBER_GOLD)
    x_cursor = draw_vcentered(x_cursor, sep_str, font_rail_reg, PERIWINKLE)
    x_cursor = draw_vcentered(x_cursor, captain_str, font_rail_reg, STARLIGHT)

    # Bottom-rail right text bay: `PLATE XX // ENTERPRISE: LCARS EDITION`
    # Right rounded pill cap: x = 2740..2836 (96px wide, Peach-Tan #ff9966)
    draw_pill_right(draw, 2740 * S, y_b0, 2836 * S, y_b1, PEACH_TAN)

    plate_prefix = f"PLATE {plate.plate_num:02d}"
    plate_sep = "  //  "
    edition_str = "ENTERPRISE: LCARS EDITION"

    bb_p = draw.textbbox((0, 0), plate_prefix, font=font_rail_bold)
    bb_s = draw.textbbox((0, 0), plate_sep, font=font_rail_reg)
    bb_e = draw.textbbox((0, 0), edition_str, font=font_rail_reg)
    right_total_w = (bb_p[2] - bb_p[0]) + (bb_s[2] - bb_s[0]) + (bb_e[2] - bb_e[0])

    right_text_start = 2716 * S - right_total_w
    rx = right_text_start
    rx = draw_vcentered(rx, plate_prefix, font_rail_bold, ICE_CYAN)
    rx = draw_vcentered(rx, plate_sep, font_rail_reg, LAVENDER)
    draw_vcentered(rx, edition_str, font_rail_reg, BRIDGE_WHITE)

    # Dynamic middle LCARS bridge pills between left text bay and right text bay
    mid_start = x_cursor + 28 * S
    mid_end = right_text_start - 28 * S
    avail = mid_end - mid_start
    if avail > 90 * S:
        # Split into 2 or 3 crisp LCARS pills (Periwinkle, Lavender, Amber-Gold)
        g = 12 * S
        if avail > 260 * S:
            w1 = int((avail - 2 * g) * 0.52)
            w2 = int((avail - 2 * g) * 0.30)
            w3 = avail - 2 * g - w1 - w2
            draw.rectangle([mid_start, y_b0, mid_start + w1, y_b1], fill=PERIWINKLE)
            draw.rectangle([mid_start + w1 + g, y_b0, mid_start + w1 + g + w2, y_b1], fill=LAVENDER)
            draw.rectangle([mid_start + w1 + w2 + 2 * g, y_b0, mid_end, y_b1], fill=AMBER_GOLD)
        else:
            w1 = int((avail - g) * 0.62)
            draw.rectangle([mid_start, y_b0, mid_start + w1, y_b1], fill=PERIWINKLE)
            draw.rectangle([mid_start + w1 + g, y_b0, mid_end, y_b1], fill=LAVENDER)
    elif avail > 24 * S:
        draw.rectangle([mid_start, y_b0, mid_end, y_b1], fill=PERIWINKLE)

    # 4. Crisp inner viewport bezel around the 2672x1503 artwork box (x=164..2836, y=130..1633)
    vx0, vy0, vx1, vy1 = 164 * S, 130 * S, 2836 * S, 1633 * S
    # Outer subtle Starship Slate border
    draw.rectangle([vx0 - 3 * S, vy0 - 3 * S, vx1 + 3 * S, vy1 + 3 * S], outline=SLATE_SURFACE, width=2 * S)
    # Corner registration ticks in Amber-Gold & Periwinkle
    tick = 26 * S
    tw_line = 3 * S
    # Top-left tick (Amber-Gold)
    draw.rectangle([vx0 - 4 * S, vy0 - 4 * S, vx0 + tick, vy0 - 4 * S + tw_line], fill=AMBER_GOLD)
    draw.rectangle([vx0 - 4 * S, vy0 - 4 * S, vx0 - 4 * S + tw_line, vy0 + tick], fill=AMBER_GOLD)
    # Top-right tick (Periwinkle)
    draw.rectangle([vx1 - tick, vy0 - 4 * S, vx1 + 4 * S, vy0 - 4 * S + tw_line], fill=PERIWINKLE)
    draw.rectangle([vx1 + 4 * S - tw_line, vy0 - 4 * S, vx1 + 4 * S, vy0 + tick], fill=PERIWINKLE)
    # Bottom-left tick (Peach-Tan)
    draw.rectangle([vx0 - 4 * S, vy1 + 4 * S - tw_line, vx0 + tick, vy1 + 4 * S], fill=PEACH_TAN)
    draw.rectangle([vx0 - 4 * S, vy1 - tick, vx0 - 4 * S + tw_line, vy1 + 4 * S], fill=PEACH_TAN)
    # Bottom-right tick (Ice Cyan)
    draw.rectangle([vx1 - tick, vy1 + 4 * S - tw_line, vx1 + 4 * S, vy1 + 4 * S], fill=ICE_CYAN)
    draw.rectangle([vx1 + 4 * S - tw_line, vy1 - tick, vx1 + 4 * S, vy1 + 4 * S], fill=ICE_CYAN)

    # Downsample 2x -> 1x with LANCZOS for silky-smooth anti-aliased LCARS geometry
    return layer.resize((WIDTH, HEIGHT), Image.Resampling.LANCZOS)


def process_plate(plate: StarshipPlate, source_dir: Path, output_dir: Path, assets_dir: Path) -> tuple[int, str, int]:
    src_path = source_dir / plate.source_name
    if not src_path.is_file():
        raise FileNotFoundError(f"Missing source artwork: {src_path}")

    canvas = render_lcars_overlay(plate)

    # Strict aspect-ratio containment (2688x1512 -> 2672x1503, exact 16:9, zero crop/distortion)
    vx0, vy0 = 164, 130
    target_w, target_h = 2672, 1503
    with Image.open(src_path) as im:
        im_rgb = im.convert("RGB")
        sw, sh = im_rgb.size
        scale = min(target_w / sw, target_h / sh)
        nw = round(sw * scale)
        nh = round(sh * scale)
        resized = im_rgb.resize((nw, nh), Image.Resampling.LANCZOS)
        ox = vx0 + (target_w - nw) // 2
        oy = vy0 + (target_h - nh) // 2
        canvas.paste(resized, (ox, oy))

    out_name = f"{plate.plate_num:02d}-{plate.slug}.webp"
    out_path = output_dir / out_name
    canvas.save(
        out_path,
        format="WEBP",
        quality=WEBP_QUALITY,
        method=6,
    )

    # Preview thumbnail for README (960x600 WebP)
    prev_name = f"preview-{plate.plate_num:02d}-{plate.slug}.webp"
    prev_path = assets_dir / prev_name
    thumb = canvas.resize((960, 600), Image.Resampling.LANCZOS)
    thumb.save(prev_path, format="WEBP", quality=80, method=6)

    return plate.plate_num, out_name, out_path.stat().st_size


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate LCARS-framed Enterprise wallpapers.")
    parser.add_argument("--source-dir", type=Path, required=True)
    parser.add_argument("--output-dir", type=Path, default=Path("backgrounds"))
    parser.add_argument("--assets-dir", type=Path, default=Path("assets"))
    args = parser.parse_args()

    args.output_dir.mkdir(parents=True, exist_ok=True)
    args.assets_dir.mkdir(parents=True, exist_ok=True)

    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as ex:
        futures = [
            ex.submit(process_plate, plate, args.source_dir, args.output_dir, args.assets_dir)
            for plate in PLATES
        ]
        results = [f.result() for f in futures]

    for num, name, size in sorted(results):
        print(f"  [Plate {num:02d}] {name} ({size / 1024:.1f} KiB)")


if __name__ == "__main__":
    main()
