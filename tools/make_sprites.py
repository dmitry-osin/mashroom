"""Generates the game's vector sprite assets (SVG) into assets/sprites/."""
from pathlib import Path
import math
import random

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)


def save(name: str, svg: str) -> None:
    (OUT / name).write_text(svg.strip() + "\n", encoding="utf-8")


def tree(tone: str, base: str, mid: str, light: str, hi: str, leaf: str) -> str:
    outer = []
    for i in range(8):
        a = math.tau * i / 8.0 + 0.2
        x = 100 + math.cos(a) * 43
        y = 96 + math.sin(a) * 43
        outer.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="52" fill="{base}"/>')
    inner = []
    for i in range(5):
        a = math.tau * i / 5.0 - 0.5
        x = 100 + math.cos(a) * 34 - 7
        y = 96 + math.sin(a) * 34 - 20
        inner.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="32" fill="{light}"/>')
    leaves = []
    for i in range(14):
        a = math.tau * i / 14.0 + 0.4
        r = 30 + (i % 3) * 16
        x = 100 + math.cos(a) * r
        y = 96 + math.sin(a) * r - 6
        rot = (i * 37) % 180
        leaves.append(
            f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="9" ry="4" fill="{leaf}" opacity="0.38" transform="rotate({rot} {x:.1f} {y:.1f})"/>'
        )
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200" viewBox="0 0 200 200">
  <defs>
    <radialGradient id="canopy_{tone}" cx="36%" cy="28%" r="78%">
      <stop offset="0" stop-color="{light}"/>
      <stop offset="0.55" stop-color="{mid}"/>
      <stop offset="1" stop-color="{base}"/>
    </radialGradient>
    <radialGradient id="trunk_{tone}" cx="35%" cy="30%" r="75%">
      <stop offset="0" stop-color="#634a35"/>
      <stop offset="1" stop-color="#3f2d20"/>
    </radialGradient>
  </defs>
  <ellipse cx="109" cy="128" rx="84" ry="54" fill="#000000" opacity="0.26"/>
  <circle cx="100" cy="110" r="29" fill="url(#trunk_{tone})"/>
  <ellipse cx="100" cy="116" rx="16" ry="21" fill="#2f2118" opacity="0.55"/>
  {''.join(outer)}
  <circle cx="100" cy="95" r="61" fill="url(#canopy_{tone})"/>
  {''.join(inner)}
  {''.join(leaves)}
  <circle cx="74" cy="62" r="17" fill="{hi}" opacity="0.55"/>
  <ellipse cx="66" cy="55" rx="11" ry="6" fill="#ffffff" opacity="0.10" transform="rotate(-28 66 55)"/>
</svg>
"""


def bush() -> str:
    outer = []
    shades = ["#234c2b", "#2b5c34", "#2a5a33", "#24522f"]
    for i in range(10):
        a = math.tau * i / 10.0 + 0.25
        x = 100 + math.cos(a) * 40
        y = 100 + math.sin(a) * 35
        outer.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="33" fill="{shades[i % 4]}"/>')
    hi = []
    for i in range(6):
        a = math.tau * i / 6.0 - 0.4
        x = 100 + math.cos(a) * 34 - 3
        y = 100 + math.sin(a) * 31 - 7
        hi.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="21" fill="#3c7641"/>')
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200" viewBox="0 0 200 200">
  <defs>
    <radialGradient id="hole" cx="50%" cy="45%" r="55%">
      <stop offset="0" stop-color="#06160c" stop-opacity="0.94"/>
      <stop offset="0.62" stop-color="#0a2113" stop-opacity="0.78"/>
      <stop offset="1" stop-color="#153823" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="leafA" cx="35%" cy="28%" r="80%">
      <stop offset="0" stop-color="#4f9457"/>
      <stop offset="0.55" stop-color="#33703f"/>
      <stop offset="1" stop-color="#1c462a"/>
    </radialGradient>
  </defs>
  <ellipse cx="107" cy="126" rx="82" ry="54" fill="#000000" opacity="0.24"/>
  <circle cx="100" cy="101" r="72" fill="#14301f"/>
  {''.join(outer)}
  {''.join(hi)}
  <circle cx="100" cy="97" r="43" fill="url(#leafA)" opacity="0.75"/>
  <circle cx="100" cy="106" r="39" fill="url(#hole)"/>
  <ellipse cx="100" cy="85" rx="27" ry="11" fill="#5ea267" opacity="0.35"/>
  <circle cx="64" cy="86" r="4.5" fill="#e35a4a"/>
  <circle cx="63" cy="84.5" r="1.5" fill="#ffb3a6"/>
  <circle cx="74" cy="74" r="3.5" fill="#f07a58"/>
  <circle cx="135" cy="112" r="4.2" fill="#e35a4a"/>
  <circle cx="133.5" cy="110.5" r="1.4" fill="#ffb3a6"/>
</svg>
"""


def mushroom() -> str:
    spots = [
        (52, 72, 11, 9, -18),
        (82, 60, 13, 11, 8),
        (110, 76, 10, 8, 20),
        (124, 96, 6, 5, 0),
        (69, 96, 8, 6, -8),
        (95, 92, 7, 5.5, 12),
        (37, 94, 5, 4, 0),
    ]
    spot_svg = "".join(
        f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="#fff8ea" transform="rotate({rot} {x} {y})"/>'
        for x, y, rx, ry, rot in spots
    )
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="160" height="180" viewBox="0 0 160 180">
  <defs>
    <radialGradient id="cap" cx="34%" cy="24%" r="82%">
      <stop offset="0" stop-color="#f25a4c"/>
      <stop offset="0.45" stop-color="#dc3b32"/>
      <stop offset="1" stop-color="#9e2224"/>
    </radialGradient>
    <linearGradient id="stem" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0" stop-color="#e5cfa9"/>
      <stop offset="0.35" stop-color="#fff7e5"/>
      <stop offset="0.7" stop-color="#f4e5c6"/>
      <stop offset="1" stop-color="#d9c29b"/>
    </linearGradient>
    <linearGradient id="skirt" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#fff8e8"/>
      <stop offset="1" stop-color="#e7d2ae"/>
    </linearGradient>
    <linearGradient id="shoe" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#f3dfbb"/>
      <stop offset="1" stop-color="#d3b98f"/>
    </linearGradient>
  </defs>
  <ellipse cx="83" cy="158" rx="43" ry="14" fill="#000000" opacity="0.28"/>

  <!-- Little feet -->
  <ellipse cx="65" cy="152" rx="14" ry="8" fill="url(#shoe)"/>
  <ellipse cx="95" cy="152" rx="14" ry="8" fill="url(#shoe)"/>

  <!-- Stem body -->
  <path d="M62 143 Q56 108 66 86 Q80 72 94 86 Q104 108 98 143 Q80 152 62 143 Z" fill="url(#stem)"/>
  <ellipse cx="70" cy="104" rx="6" ry="18" fill="#ffffff" opacity="0.38" transform="rotate(8 70 104)"/>

  <!-- Skirt ring -->
  <ellipse cx="80" cy="129" rx="36" ry="11" fill="url(#skirt)"/>
  <path d="M45 130 Q80 143 115 130" fill="none" stroke="#cdb58c" stroke-width="2.5" opacity="0.75"/>
  <path d="M52 135 Q80 146 108 135" fill="none" stroke="#e2cba2" stroke-width="2" opacity="0.7"/>

  <!-- Cap underside -->
  <ellipse cx="80" cy="112" rx="60" ry="18" fill="#a82322"/>
  <ellipse cx="80" cy="110" rx="54" ry="12" fill="#7f191c" opacity="0.45"/>

  <!-- Red cap dome -->
  <path d="M20 112 C20 62 45 33 80 33 C115 33 140 62 140 112 C120 123 40 123 20 112 Z" fill="url(#cap)"/>
  <path d="M35 89 Q43 58 69 46" fill="none" stroke="#ffb3a6" stroke-width="6" stroke-linecap="round" opacity="0.42"/>
  {spot_svg}

  <!-- Face -->
  <ellipse cx="58" cy="120" rx="6" ry="4" fill="#ff8a8a" opacity="0.55"/>
  <ellipse cx="102" cy="120" rx="6" ry="4" fill="#ff8a8a" opacity="0.55"/>
  <ellipse cx="68" cy="111" rx="5" ry="6" fill="#2b2420"/>
  <ellipse cx="92" cy="111" rx="5" ry="6" fill="#2b2420"/>
  <circle cx="66.4" cy="108.8" r="1.8" fill="#ffffff" opacity="0.9"/>
  <circle cx="90.4" cy="108.8" r="1.8" fill="#ffffff" opacity="0.9"/>
  <path d="M72 123 Q80 131 88 123" fill="none" stroke="#6b4034" stroke-width="3" stroke-linecap="round"/>
</svg>
"""


def leaves_cover() -> str:
    return """
<svg xmlns="http://www.w3.org/2000/svg" width="170" height="100" viewBox="0 0 170 100">
  <defs>
    <linearGradient id="lg1" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0" stop-color="#5fa267"/>
      <stop offset="1" stop-color="#2c653b"/>
    </linearGradient>
    <linearGradient id="lg2" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0" stop-color="#4b8d58"/>
      <stop offset="1" stop-color="#245430"/>
    </linearGradient>
  </defs>
  <path d="M8 62 Q28 30 62 40 Q46 72 8 62 Z" fill="url(#lg1)" opacity="0.95"/>
  <path d="M12 61 Q36 47 56 43" fill="none" stroke="#8cc68f" stroke-width="2" opacity="0.55"/>
  <path d="M162 58 Q140 26 108 38 Q124 72 162 58 Z" fill="url(#lg1)" opacity="0.95"/>
  <path d="M158 57 Q134 45 114 41" fill="none" stroke="#8cc68f" stroke-width="2" opacity="0.55"/>
  <path d="M48 80 Q66 48 98 62 Q84 92 48 80 Z" fill="url(#lg2)" opacity="0.95"/>
  <path d="M52 79 Q72 65 92 63" fill="none" stroke="#7dbb84" stroke-width="2" opacity="0.5"/>
  <path d="M123 82 Q102 52 72 64 Q86 93 123 82 Z" fill="url(#lg2)" opacity="0.95"/>
  <path d="M119 81 Q100 67 78 65" fill="none" stroke="#7dbb84" stroke-width="2" opacity="0.5"/>
  <circle cx="30" cy="55" r="3" fill="#e35a4a"/>
  <circle cx="143" cy="50" r="2.8" fill="#f07a58"/>
</svg>
"""


def picker(
    key: str,
    coat_dark: str,
    coat_mid: str,
    coat_light: str,
    accent_dark: str,
    accent: str,
    accent_light: str,
    style: str,
) -> str:
    # Face varies a little per picker while sharing the same silhouette.
    extra = ""
    if style == "mashik":
        # Young woman in a kerchief tied under the chin (no glasses, no grey hair).
        extra = f"""
  <path d="M43 66 Q42 36 70 30 Q98 36 97 66 Q89 57 80 54 Q75 51 70 51 Q65 51 60 54 Q51 57 43 66 Z" fill="url(#accent_{key})" stroke="{accent_dark}" stroke-width="2" stroke-linejoin="round"/>
  <path d="M47 63 Q54 55 62 54 Q54 59 51 68 Z" fill="{accent_light}" opacity="0.55"/>
  <path d="M58 38 Q70 32 82 38" fill="none" stroke="{accent_light}" stroke-width="2.2" stroke-linecap="round" opacity="0.55"/>
  <path d="M48 63 Q53 58 61 57 Q55 61 53 69 Z" fill="#6b4226" opacity="0.9"/>
  <path d="M92 63 Q87 58 79 57 Q85 61 87 69 Z" fill="#6b4226" opacity="0.9"/>
  <path d="M59 61 Q63 59 66 61" fill="none" stroke="#6b4226" stroke-width="2" stroke-linecap="round"/>
  <path d="M74 61 Q77 59 81 61" fill="none" stroke="#6b4226" stroke-width="2" stroke-linecap="round"/>
  <path d="M63 81 Q70 87 77 81" fill="none" stroke="#b65c5c" stroke-width="2.6" stroke-linecap="round"/>
  <path d="M63 90 Q56 95 51 99 Q60 99 67 92 Z" fill="{accent_dark}"/>
  <path d="M77 90 Q84 95 89 99 Q80 99 73 92 Z" fill="{accent_dark}"/>
  <circle cx="70" cy="90" r="5.4" fill="{accent}"/>
  <circle cx="68.2" cy="88" r="1.6" fill="{accent_light}" opacity="0.85"/>
"""
    elif style == "papushka":
        extra = f"""
  <path d="M54 76 Q56 96 70 98 Q84 96 86 76 Q80 88 70 88 Q60 88 54 76 Z" fill="#ddd7cb"/>
  <path d="M62 79 Q70 74 78 79" fill="none" stroke="#f4f0e6" stroke-width="3.5" stroke-linecap="round"/>
  <path d="M62 84 Q70 88 78 84" fill="none" stroke="#8a5543" stroke-width="2" stroke-linecap="round"/>
  <path d="M45 48 Q47 33 70 32 Q93 33 95 48 Z" fill="{accent}"/>
  <ellipse cx="70" cy="48" rx="31" ry="8" fill="{accent_dark}"/>
  <circle cx="70" cy="34" r="4" fill="{accent_light}" opacity="0.8"/>
  <path d="M58 62 Q62 60 66 62" fill="none" stroke="#d7d1c4" stroke-width="3" stroke-linecap="round"/>
  <path d="M74 62 Q78 60 82 62" fill="none" stroke="#d7d1c4" stroke-width="3" stroke-linecap="round"/>
"""
    else:
        extra = f"""
  <path d="M44 52 Q50 33 70 33 Q90 33 96 52 Z" fill="{accent}"/>
  <path d="M62 52 Q76 44 97 53 Q82 60 64 57 Z" fill="{accent_dark}"/>
  <circle cx="70" cy="34" r="3.5" fill="{accent_light}"/>
  <circle cx="58" cy="75" r="1.4" fill="#b97a5a"/>
  <circle cx="63" cy="78" r="1.4" fill="#b97a5a"/>
  <circle cx="77" cy="78" r="1.4" fill="#b97a5a"/>
  <circle cx="82" cy="75" r="1.4" fill="#b97a5a"/>
  <path d="M64 86 Q70 91 76 86" fill="none" stroke="#8a5543" stroke-width="2.5" stroke-linecap="round"/>
"""
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="140" height="160" viewBox="0 0 140 160">
  <defs>
    <linearGradient id="coat_{key}" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0" stop-color="{coat_light}"/>
      <stop offset="0.45" stop-color="{coat_mid}"/>
      <stop offset="1" stop-color="{coat_dark}"/>
    </linearGradient>
    <linearGradient id="accent_{key}" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0" stop-color="{accent_light}"/>
      <stop offset="0.5" stop-color="{accent}"/>
      <stop offset="1" stop-color="{accent_dark}"/>
    </linearGradient>
    <radialGradient id="skin_{key}" cx="40%" cy="32%" r="75%">
      <stop offset="0" stop-color="#ffe1bc"/>
      <stop offset="0.7" stop-color="#f0c79b"/>
      <stop offset="1" stop-color="#d8a878"/>
    </radialGradient>
  </defs>
  <ellipse cx="72" cy="144" rx="43" ry="15" fill="#000000" opacity="0.30"/>

  <!-- Shoes -->
  <ellipse cx="57" cy="136" rx="12" ry="8" fill="#3a3733"/>
  <ellipse cx="83" cy="136" rx="12" ry="8" fill="#3a3733"/>

  <!-- Basket with a tiny mushroom already inside -->
  <ellipse cx="105" cy="112" rx="23" ry="27" fill="#a9743e"/>
  <ellipse cx="105" cy="112" rx="15" ry="19" fill="#7c5229"/>
  <path d="M91 102 Q105 118 119 102" fill="none" stroke="#c79358" stroke-width="2.5" opacity="0.7"/>
  <path d="M88 95 Q105 68 122 95" fill="none" stroke="#6a4422" stroke-width="5" stroke-linecap="round"/>
  <ellipse cx="101" cy="95" rx="11" ry="6.5" fill="#d73c32"/>
  <ellipse cx="101" cy="89" rx="10" ry="5" fill="#e3564a"/>
  <ellipse cx="103" cy="100" rx="4" ry="8" fill="#f4e5c5"/>
  <circle cx="97" cy="92" r="1.6" fill="#fff8ea"/>
  <circle cx="104" cy="88" r="1.4" fill="#fff8ea"/>

  <!-- Coat -->
  <ellipse cx="70" cy="99" rx="34" ry="44" fill="url(#coat_{key})"/>
  <path d="M42 92 Q36 112 46 128 Q50 114 48 96 Z" fill="{coat_dark}" opacity="0.75"/>
  <ellipse cx="55" cy="92" rx="10" ry="23" fill="#ffffff" opacity="0.10" transform="rotate(10 55 92)"/>
  <path d="M70 60 L62 78 L70 86 L78 78 Z" fill="{accent}" opacity="0.9"/>
  <circle cx="70" cy="102" r="3" fill="{accent_light}" opacity="0.85"/>
  <circle cx="70" cy="116" r="3" fill="{accent_light}" opacity="0.85"/>
  <ellipse cx="34" cy="101" rx="10" ry="21" fill="url(#coat_{key})" transform="rotate(18 34 101)"/>
  <ellipse cx="38" cy="120" rx="8" ry="9" fill="url(#skin_{key})"/>
  <ellipse cx="101" cy="94" rx="9" ry="19" fill="url(#coat_{key})" transform="rotate(-16 101 94)"/>

  <!-- Head -->
  <ellipse cx="70" cy="66" rx="23" ry="25" fill="url(#skin_{key})"/>
  <ellipse cx="56" cy="79" rx="5" ry="3.5" fill="#ff9b9b" opacity="0.5"/>
  <ellipse cx="84" cy="79" rx="5" ry="3.5" fill="#ff9b9b" opacity="0.5"/>
  <circle cx="62" cy="68" r="3.2" fill="#2b2420"/>
  <circle cx="78" cy="68" r="3.2" fill="#2b2420"/>
  <circle cx="61" cy="67" r="1.1" fill="#ffffff" opacity="0.9"/>
  <circle cx="77" cy="67" r="1.1" fill="#ffffff" opacity="0.9"/>
  {extra}
</svg>
"""


def basket(full: bool) -> str:
    friend = ""
    if full:
        friend = """
  <ellipse cx="75" cy="90" rx="15" ry="20" fill="#f6e7c8"/>
  <ellipse cx="68" cy="94" rx="5" ry="7" fill="#f0c79b" opacity="0.55"/>
  <ellipse cx="75" cy="60" rx="29" ry="21" fill="url(#friendCap)"/>
  <ellipse cx="61" cy="55" rx="7" ry="5" fill="#fff8ea" transform="rotate(-16 61 55)"/>
  <ellipse cx="82" cy="50" rx="8" ry="5.5" fill="#fff8ea" transform="rotate(8 82 50)"/>
  <ellipse cx="92" cy="63" rx="5" ry="3.6" fill="#fff8ea"/>
  <ellipse cx="75" cy="74" rx="5.5" ry="6.5" fill="#2b2420"/>
  <circle cx="75" cy="71.5" r="1.8" fill="#ffffff" opacity="0.9"/>
  <ellipse cx="66" cy="81" rx="4.5" ry="2.7" fill="#ff8a8a" opacity="0.55"/>
  <ellipse cx="84" cy="81" rx="4.5" ry="2.7" fill="#ff8a8a" opacity="0.55"/>
  <path d="M70 83 Q75 88 80 83" fill="none" stroke="#6b4034" stroke-width="2.2" stroke-linecap="round"/>
"""
    else:
        friend = """
  <ellipse cx="75" cy="84" rx="28" ry="10" fill="#3c2717"/>
  <ellipse cx="61" cy="82" rx="7" ry="3.5" fill="#3f7d4e" transform="rotate(-20 61 82)"/>
  <ellipse cx="89" cy="80" rx="6" ry="3" fill="#4c8f58" transform="rotate(24 89 80)"/>
"""
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="150" height="150" viewBox="0 0 150 150">
  <defs>
    <radialGradient id="basketGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0" stop-color="#ffd87a" stop-opacity="0.45"/>
      <stop offset="0.6" stop-color="#ffb347" stop-opacity="0.16"/>
      <stop offset="1" stop-color="#ffb347" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="friendCap" cx="34%" cy="24%" r="82%">
      <stop offset="0" stop-color="#ffd86b"/>
      <stop offset="0.5" stop-color="#f0a63a"/>
      <stop offset="1" stop-color="#b96a1d"/>
    </radialGradient>
    <linearGradient id="basketBody" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0" stop-color="#d39a58"/>
      <stop offset="0.5" stop-color="#ad733b"/>
      <stop offset="1" stop-color="#7a4d25"/>
    </linearGradient>
    <linearGradient id="basketIn" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#6b4423"/>
      <stop offset="1" stop-color="#3c2717"/>
    </linearGradient>
  </defs>
  <ellipse cx="77" cy="133" rx="44" ry="13" fill="#000000" opacity="0.30"/>
  {'' if not full else '<circle cx="75" cy="80" r="64" fill="url(#basketGlow)"/>'}
  <path d="M30 86 Q75 34 120 86" fill="none" stroke="#7c5229" stroke-width="8" stroke-linecap="round"/>
  <path d="M34 84 Q75 42 116 84" fill="none" stroke="#b07a42" stroke-width="3" stroke-linecap="round" opacity="0.7"/>
  <ellipse cx="75" cy="87" rx="46" ry="17" fill="#6b4423"/>
  <ellipse cx="75" cy="88" rx="40" ry="12" fill="url(#basketIn)"/>
  {friend}
  <path d="M29 90 Q75 112 121 90 L112 125 Q75 141 38 125 Z" fill="url(#basketBody)"/>
  <path d="M35 104 Q75 124 115 104" fill="none" stroke="#e3b57e" stroke-width="3" opacity="0.55"/>
  <path d="M41 118 Q75 134 109 118" fill="none" stroke="#6f4724" stroke-width="3" opacity="0.5"/>
  <path d="M50 97 L56 128 M75 101 L75 134 M100 97 L94 128" fill="none" stroke="#7a4f28" stroke-width="2.4" opacity="0.45"/>
  <path d="M29 90 Q75 112 121 90" fill="none" stroke="#e3b57e" stroke-width="4" stroke-linecap="round" opacity="0.8"/>
  <ellipse cx="57" cy="97" rx="16" ry="5" fill="#ffffff" opacity="0.10"/>
</svg>
"""


def friend() -> str:
    return """
<svg xmlns="http://www.w3.org/2000/svg" width="100" height="110" viewBox="0 0 100 110">
  <defs>
    <radialGradient id="capF" cx="34%" cy="24%" r="82%">
      <stop offset="0" stop-color="#ffd86b"/>
      <stop offset="0.5" stop-color="#f0a63a"/>
      <stop offset="1" stop-color="#b96a1d"/>
    </radialGradient>
    <linearGradient id="stemF" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0" stop-color="#e5cfa9"/>
      <stop offset="0.4" stop-color="#fff7e5"/>
      <stop offset="1" stop-color="#d9c29b"/>
    </linearGradient>
  </defs>
  <ellipse cx="52" cy="99" rx="28" ry="9" fill="#000000" opacity="0.28"/>
  <ellipse cx="43" cy="96" rx="9" ry="5" fill="url(#stemF)"/>
  <ellipse cx="61" cy="96" rx="9" ry="5" fill="url(#stemF)"/>
  <path d="M39 91 Q36 72 43 58 Q51 50 59 58 Q66 72 63 91 Q51 97 39 91 Z" fill="url(#stemF)"/>
  <ellipse cx="51" cy="53" rx="34" ry="22" fill="url(#capF)"/>
  <ellipse cx="51" cy="55" rx="28" ry="8" fill="#9e5a16" opacity="0.4"/>
  <ellipse cx="32" cy="48" rx="9" ry="6" fill="#fff8ea" transform="rotate(-16 32 48)"/>
  <ellipse cx="56" cy="43" rx="10" ry="6.5" fill="#fff8ea" transform="rotate(8 56 43)"/>
  <ellipse cx="73" cy="53" rx="7" ry="4.6" fill="#fff8ea"/>
  <ellipse cx="43" cy="71" rx="4" ry="4.8" fill="#2b2420"/>
  <ellipse cx="59" cy="71" rx="4" ry="4.8" fill="#2b2420"/>
  <circle cx="42" cy="69.5" r="1.3" fill="#ffffff" opacity="0.9"/>
  <circle cx="58" cy="69.5" r="1.3" fill="#ffffff" opacity="0.9"/>
  <ellipse cx="34" cy="78" rx="4" ry="2.4" fill="#ff8a8a" opacity="0.55"/>
  <ellipse cx="68" cy="78" rx="4" ry="2.4" fill="#ff8a8a" opacity="0.55"/>
  <path d="M46 80 Q51 85 56 80" fill="none" stroke="#6b4034" stroke-width="2.4" stroke-linecap="round"/>
</svg>
"""


def wild_mushroom() -> str:
    return """
<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">
  <defs>
    <radialGradient id="capW" cx="34%" cy="24%" r="82%">
      <stop offset="0" stop-color="#f2a85a"/>
      <stop offset="0.5" stop-color="#d97732"/>
      <stop offset="1" stop-color="#94451b"/>
    </radialGradient>
    <linearGradient id="stemW" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0" stop-color="#e5cfa9"/>
      <stop offset="0.4" stop-color="#fff7e5"/>
      <stop offset="1" stop-color="#d4ba90"/>
    </linearGradient>
  </defs>
  <ellipse cx="52" cy="86" rx="27" ry="8" fill="#000000" opacity="0.28"/>
  <ellipse cx="43" cy="83" rx="9" ry="5" fill="url(#stemW)"/>
  <ellipse cx="61" cy="83" rx="9" ry="5" fill="url(#stemW)"/>
  <path d="M39 79 Q36 62 43 51 Q51 44 59 51 Q66 62 63 79 Q51 85 39 79 Z" fill="url(#stemW)"/>
  <ellipse cx="51" cy="43" rx="32" ry="21" fill="url(#capW)"/>
  <ellipse cx="51" cy="46" rx="26" ry="7" fill="#7c3614" opacity="0.42"/>
  <ellipse cx="32" cy="38" rx="8.5" ry="5.5" fill="#fff4dc" transform="rotate(-16 32 38)"/>
  <ellipse cx="55" cy="33" rx="9.5" ry="6" fill="#fff4dc" transform="rotate(8 55 33)"/>
  <ellipse cx="72" cy="43" rx="6.5" ry="4.2" fill="#fff4dc"/>
  <ellipse cx="43" cy="61" rx="4" ry="4.8" fill="#2b2420"/>
  <ellipse cx="59" cy="61" rx="4" ry="4.8" fill="#2b2420"/>
  <circle cx="42" cy="59.5" r="1.3" fill="#ffffff" opacity="0.9"/>
  <circle cx="58" cy="59.5" r="1.3" fill="#ffffff" opacity="0.9"/>
  <ellipse cx="34" cy="68" rx="4" ry="2.4" fill="#ff8a8a" opacity="0.55"/>
  <ellipse cx="68" cy="68" rx="4" ry="2.4" fill="#ff8a8a" opacity="0.55"/>
  <path d="M46 70 Q51 75 56 70" fill="none" stroke="#6b4034" stroke-width="2.4" stroke-linecap="round"/>
</svg>
"""


def _star_polygon(cx: float, cy: float, outer: float, inner: float, rotation: float = -math.pi / 2.0) -> str:
    pts = []
    for i in range(10):
        r = outer if i % 2 == 0 else inner
        a = rotation + math.pi * i / 5.0
        pts.append(f"{cx + math.cos(a) * r:.1f},{cy + math.sin(a) * r:.1f}")
    return " ".join(pts)


def stun_stars() -> str:
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="120" height="64" viewBox="0 0 120 64">
  <defs>
    <radialGradient id="starGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0" stop-color="#fff3a8" stop-opacity="0.55"/>
      <stop offset="1" stop-color="#ffd84a" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <circle cx="60" cy="32" r="31" fill="url(#starGlow)"/>
  <circle cx="23" cy="42" r="18" fill="url(#starGlow)"/>
  <circle cx="97" cy="40" r="18" fill="url(#starGlow)"/>
  <polygon points="{_star_polygon(23, 43, 12, 5, -1.7)}" fill="#ffe066" stroke="#4a3316" stroke-width="3" stroke-linejoin="round"/>
  <polygon points="{_star_polygon(97, 41, 11, 4.6, -1.3)}" fill="#ffe066" stroke="#4a3316" stroke-width="3" stroke-linejoin="round"/>
  <polygon points="{_star_polygon(60, 31, 19, 8, -1.57)}" fill="#fff07a" stroke="#4a3316" stroke-width="3.4" stroke-linejoin="round"/>
  <circle cx="54" cy="24" r="2.4" fill="#ffffff" opacity="0.9"/>
  <circle cx="20" cy="38" r="1.8" fill="#ffffff" opacity="0.85"/>
  <circle cx="94" cy="36" r="1.8" fill="#ffffff" opacity="0.85"/>
</svg>
"""


def spore_smoke() -> str:
    puffs = [
        (110, 105, 68, "#eef7d8", 0.72),
        (70, 125, 52, "#d9eec2", 0.62),
        (152, 124, 54, "#dff0c8", 0.62),
        (92, 76, 48, "#f7f9e4", 0.60),
        (134, 80, 46, "#edf4d5", 0.55),
        (60, 95, 34, "#e5f2d0", 0.45),
        (163, 92, 34, "#e5f2d0", 0.45),
    ]
    circles = []
    for cx, cy, r, col, op in puffs:
        circles.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{col}" opacity="{op}"/>')
    dots = []
    rnd = random.Random(15)
    for _ in range(28):
        a = rnd.uniform(0, math.tau)
        d = rnd.uniform(12, 86)
        x = 110 + math.cos(a) * d
        y = 106 + math.sin(a) * d * 0.78
        r = rnd.uniform(1.6, 4.2)
        dots.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="#fffbe0" opacity="{rnd.uniform(0.35, 0.75):.2f}"/>')
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="220" height="220" viewBox="0 0 220 220">
  <defs>
    <radialGradient id="smokeCore" cx="50%" cy="48%" r="50%">
      <stop offset="0" stop-color="#f8fbe8" stop-opacity="0.88"/>
      <stop offset="0.55" stop-color="#e6f2cf" stop-opacity="0.62"/>
      <stop offset="0.82" stop-color="#cfe6b4" stop-opacity="0.28"/>
      <stop offset="1" stop-color="#cfe6b4" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <circle cx="110" cy="108" r="102" fill="url(#smokeCore)"/>
  {''.join(circles)}
  {''.join(dots)}
</svg>
"""


def shot_glass() -> str:
    return """
<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80" viewBox="0 0 80 80">
  <defs>
    <linearGradient id="shotGlass" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.88"/>
      <stop offset="0.5" stop-color="#dff2fc" stop-opacity="0.62"/>
      <stop offset="1" stop-color="#9fd0e6" stop-opacity="0.5"/>
    </linearGradient>
    <linearGradient id="shotDrink" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#ffe27a"/>
      <stop offset="0.45" stop-color="#f0b13f"/>
      <stop offset="1" stop-color="#c47a24"/>
    </linearGradient>
    <radialGradient id="shotGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0" stop-color="#ffe08a" stop-opacity="0.42"/>
      <stop offset="1" stop-color="#ffe08a" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <circle cx="40" cy="40" r="34" fill="url(#shotGlow)"/>
  <!-- conical shot glass -->
  <path d="M24 19 L56 19 L48 56 Q40 64 32 56 Z" fill="url(#shotGlass)" stroke="#e8f5fc" stroke-width="3" stroke-linejoin="round"/>
  <!-- amber drink inside -->
  <path d="M28 32 L52 32 L46 54 Q40 60 34 54 Z" fill="url(#shotDrink)" opacity="0.95"/>
  <path d="M30 33 L34 52" fill="none" stroke="#fff2b0" stroke-width="2" stroke-linecap="round" opacity="0.65"/>
  <!-- glass highlight -->
  <path d="M29 22 L31 39" fill="none" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round" opacity="0.78"/>
  <!-- rim -->
  <ellipse cx="40" cy="19" rx="16" ry="4.5" fill="#e8f5fc" fill-opacity="0.45" stroke="#ffffff" stroke-width="2.4"/>
  <!-- stem and base -->
  <path d="M37 60 L43 60 L43 69 L37 69 Z" fill="#d6eaf5" opacity="0.7"/>
  <ellipse cx="40" cy="72" rx="18" ry="5" fill="#d6eaf5" fill-opacity="0.6" stroke="#ffffff" stroke-width="2"/>
  <!-- sparkles -->
  <path d="M63 27 l2 5 l5 2 l-5 2 l-2 5 l-2 -5 l-5 -2 l5 -2 Z" fill="#fff2a8"/>
  <path d="M16 39 l1.4 3.4 l3.4 1.4 l-3.4 1.4 l-1.4 3.4 l-1.4 -3.4 l-3.4 -1.4 l3.4 -1.4 Z" fill="#fff2a8" opacity="0.82"/>
</svg>
"""


def tea_cup() -> str:
    return """
<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80" viewBox="0 0 80 80">
  <defs>
    <linearGradient id="cupGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0" stop-color="#fff8e8"/>
      <stop offset="0.55" stop-color="#f4e5c6"/>
      <stop offset="1" stop-color="#d8bd92"/>
    </linearGradient>
    <linearGradient id="teaGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#d9905a"/>
      <stop offset="1" stop-color="#9c5326"/>
    </linearGradient>
  </defs>
  <!-- steam -->
  <path d="M29 29 C22 21 35 15 28 5" fill="none" stroke="#cfe9ff" stroke-width="3.6" stroke-linecap="round" opacity="0.88"/>
  <path d="M41 27 C34 18 47 12 40 1" fill="none" stroke="#e6f4ff" stroke-width="3.8" stroke-linecap="round" opacity="0.9"/>
  <path d="M53 29 C46 21 59 15 52 5" fill="none" stroke="#cfe9ff" stroke-width="3.4" stroke-linecap="round" opacity="0.82"/>
  <!-- handle -->
  <path d="M60 43 Q77 44 74 56 Q71 66 56 63" fill="none" stroke="#3c2a1c" stroke-width="10" stroke-linecap="round"/>
  <path d="M60 43 Q77 44 74 56 Q71 66 56 63" fill="none" stroke="#f4e5c6" stroke-width="5" stroke-linecap="round"/>
  <!-- cup body -->
  <path d="M14 35 H62 L56 69 Q38 77 20 69 Z" fill="url(#cupGrad)" stroke="#3c2a1c" stroke-width="3" stroke-linejoin="round"/>
  <path d="M18 51 Q38 58 58 51" fill="none" stroke="#3f7a52" stroke-width="5" stroke-linecap="round" opacity="0.9"/>
  <path d="M22 66 Q38 72 54 66" fill="none" stroke="#c9ad82" stroke-width="2.5" stroke-linecap="round" opacity="0.8"/>
  <!-- tea surface -->
  <ellipse cx="38" cy="35" rx="23" ry="7.5" fill="url(#teaGrad)" stroke="#3c2a1c" stroke-width="3"/>
  <ellipse cx="31" cy="33" rx="9" ry="2.6" fill="#f0b98a" opacity="0.55"/>
  <!-- little heart on the cup -->
  <path d="M38 61 C33 56 30 53 33 50 C35 48 38 50 38 52 C38 50 41 48 43 50 C46 53 43 56 38 61 Z" fill="#d9584a" opacity="0.9"/>
</svg>
"""


def firefly() -> str:
    return """
<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
  <defs>
    <radialGradient id="glow" cx="50%" cy="50%" r="50%">
      <stop offset="0" stop-color="#fffbd0" stop-opacity="1"/>
      <stop offset="0.25" stop-color="#ffe680" stop-opacity="0.9"/>
      <stop offset="0.6" stop-color="#d8e46a" stop-opacity="0.35"/>
      <stop offset="1" stop-color="#b6d94a" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <circle cx="16" cy="16" r="15" fill="url(#glow)"/>
  <circle cx="16" cy="16" r="3.2" fill="#fffde8"/>
</svg>
"""


def ground() -> str:
    rnd = random.Random(20261215)
    # Winding path points mirror the old runtime path curve.
    pts = []
    for i in range(66):
        x = -20.0 + i * 20.0
        y = 392.0 + math.sin(x * 0.0085) * 46.0 + math.sin(x * 0.021) * 16.0
        pts.append(f"{x:.1f},{y:.1f}")
    path_d = "M " + " L ".join(pts)

    dapples = []
    for cx, cy, rad in [(250, 180, 240), (900, 150, 260), (640, 500, 290), (1120, 560, 210), (120, 560, 200)]:
        dapples.append(f'<circle cx="{cx}" cy="{cy}" r="{rad}" fill="url(#dapple)"/>')

    grass = []
    for _ in range(230):
        x = rnd.uniform(8, 1272)
        y = rnd.uniform(94, 714)
        h = rnd.uniform(5, 12)
        op = rnd.uniform(0.22, 0.5)
        col = rnd.choice(["#5a8a5e", "#487a54", "#6b9a60", "#3f6f4b"])
        grass.append(
            f'<path d="M{x:.1f} {y:.1f} l{-h*0.38:.1f} {-h:.1f} M{x:.1f} {y:.1f} l0 {-h*1.2:.1f} M{x:.1f} {y:.1f} l{h*0.42:.1f} {-h*0.85:.1f}" '
            f'stroke="{col}" stroke-width="{rnd.uniform(1.2, 2.0):.1f}" stroke-linecap="round" opacity="{op:.2f}"/>'
        )

    leaves = []
    leaf_cols = ["#b85c2a", "#cf7a2e", "#8f3f22", "#d8a13e", "#e0b352"]
    for _ in range(75):
        x = rnd.uniform(10, 1270)
        y = rnd.uniform(96, 712)
        rx = rnd.uniform(4, 7)
        ry = rnd.uniform(2, 3.4)
        rot = rnd.uniform(0, 360)
        col = rnd.choice(leaf_cols)
        op = rnd.uniform(0.45, 0.8)
        leaves.append(
            f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{rx:.1f}" ry="{ry:.1f}" fill="{col}" opacity="{op:.2f}" transform="rotate({rot:.0f} {x:.1f} {y:.1f})"/>'
        )

    flowers = []
    fcols = ["#fff3d6", "#ffe08a", "#d9c7ff", "#ffd0dc"]
    for _ in range(34):
        x = rnd.uniform(22, 1258)
        y = rnd.uniform(108, 702)
        col = rnd.choice(fcols)
        petals = []
        for j in range(5):
            a = math.tau * j / 5 + rnd.uniform(0, 0.4)
            petals.append(f'<circle cx="{x + math.cos(a)*3.2:.1f}" cy="{y + math.sin(a)*3.2:.1f}" r="2.2" fill="{col}"/>')
        petals.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="1.9" fill="#f0a63a"/>')
        flowers.append("".join(petals))

    # Small pebbles / texture on the path.
    pebbles = []
    for _ in range(55):
        x = rnd.uniform(0, 1280)
        y = 392.0 + math.sin(x * 0.0085) * 46.0 + math.sin(x * 0.021) * 16.0 + rnd.uniform(-28, 28)
        pebbles.append(
            f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{rnd.uniform(3,7):.1f}" ry="{rnd.uniform(1.5,3.0):.1f}" fill="#463726" opacity="{rnd.uniform(0.22,0.42):.2f}"/>'
        )

    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720" viewBox="0 0 1280 720">
  <defs>
    <linearGradient id="bg" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#1f382a"/>
      <stop offset="0.55" stop-color="#1d3327"/>
      <stop offset="1" stop-color="#172b21"/>
    </linearGradient>
    <radialGradient id="dapple" cx="50%" cy="50%" r="50%">
      <stop offset="0" stop-color="#a8c96a" stop-opacity="0.10"/>
      <stop offset="0.55" stop-color="#8fb85e" stop-opacity="0.045"/>
      <stop offset="1" stop-color="#8fb85e" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="vignette" cx="50%" cy="46%" r="72%">
      <stop offset="0.55" stop-color="#000000" stop-opacity="0"/>
      <stop offset="1" stop-color="#000814" stop-opacity="0.36"/>
    </radialGradient>
  </defs>
  <rect width="1280" height="720" fill="url(#bg)"/>
  {''.join(dapples)}
  <!-- dirt path -->
  <path d="{path_d}" fill="none" stroke="#2a231a" stroke-width="100" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="{path_d}" fill="none" stroke="#5c4832" stroke-width="87" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="{path_d}" fill="none" stroke="#725a3d" stroke-width="64" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="{path_d}" fill="none" stroke="#8a704d" stroke-width="22" stroke-linecap="round" opacity="0.35"/>
  {''.join(pebbles)}
  {''.join(grass)}
  {''.join(leaves)}
  {''.join(flowers)}
  <rect width="1280" height="720" fill="url(#vignette)"/>
</svg>
"""


def menu_bg(width: int = 1280) -> str:
    # Atmospheric twilight forest illustration with the little mushroom as the hero.
    rnd = random.Random(77)
    fireflies = []
    for _ in range(int(round(38 * width / 1280.0))):
        x = rnd.uniform(40, width - 40)
        y = rnd.uniform(80, 620)
        r = rnd.uniform(2.0, 5.5)
        op = rnd.uniform(0.35, 0.95)
        fireflies.append(
            f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r*3.4:.1f}" fill="#ffe680" opacity="{op*0.18:.2f}"/>'
            f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="#fff7b8" opacity="{op:.2f}"/>'
        )
    tree_row1 = []
    count1 = int(round(width / 138.0)) + 1
    span1 = float(width) / float(max(1, count1 - 1))
    for i in range(count1):
        x = i * span1 + rnd.uniform(-18, 18)
        h = rnd.uniform(180, 280)
        tree_row1.append(
            f'<path d="M{x:.0f} 520 L{x-38:.0f} 520 L{x:.0f} {520-h:.0f} L{x+38:.0f} 520 Z" fill="#132b2d" opacity="0.85"/>'
        )
    tree_row2 = []
    count2 = int(round(width / 108.0)) + 2
    span2 = float(width) / float(max(1, count2 - 2))
    for i in range(count2):
        x = -20 + i * span2 + rnd.uniform(-16, 16)
        h = rnd.uniform(140, 230)
        tree_row2.append(
            f'<path d="M{x:.0f} 560 L{x-32:.0f} 560 L{x:.0f} {560-h:.0f} L{x+32:.0f} 560 Z" fill="#0d2022" opacity="0.9"/>'
        )
    grass = []
    for _ in range(int(round(90 * width / 1280.0))):
        x = rnd.uniform(0, width)
        y = rnd.uniform(590, 720)
        h = rnd.uniform(8, 22)
        col = rnd.choice(["#1f4a33", "#27583b", "#173b29"])
        grass.append(
            f'<path d="M{x:.0f} {y:.0f} q{-h*0.2:.0f} {-h*0.6:.0f} {-h*0.45:.0f} {-h:.0f} M{x:.0f} {y:.0f} q0 {-h*0.7:.0f} {h*0.1:.0f} {-h*1.15:.0f} M{x:.0f} {y:.0f} q{h*0.2:.0f} {-h*0.5:.0f} {h*0.5:.0f} {-h*0.9:.0f}" fill="none" stroke="{col}" stroke-width="3" stroke-linecap="round" opacity="0.7"/>'
        )

    sun_x = int(round(width * 0.7266))
    bush_x = width - 520
    return f"""
<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="720" viewBox="0 0 {width} 720">
  <defs>
    <linearGradient id="sky" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#2c2748"/>
      <stop offset="0.32" stop-color="#743a52"/>
      <stop offset="0.58" stop-color="#d06a4f"/>
      <stop offset="0.78" stop-color="#f2a65a"/>
      <stop offset="1" stop-color="#2b3c2c"/>
    </linearGradient>
    <radialGradient id="sunGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0" stop-color="#fff3c4" stop-opacity="1"/>
      <stop offset="0.15" stop-color="#ffd87a" stop-opacity="0.95"/>
      <stop offset="0.45" stop-color="#ff9d5c" stop-opacity="0.42"/>
      <stop offset="1" stop-color="#ff7a4d" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="leftShade" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0" stop-color="#07150f" stop-opacity="0.92"/>
      <stop offset="0.42" stop-color="#07150f" stop-opacity="0.62"/>
      <stop offset="0.72" stop-color="#07150f" stop-opacity="0.12"/>
      <stop offset="1" stop-color="#07150f" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="groundGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0" stop-color="#244532"/>
      <stop offset="1" stop-color="#10251b"/>
    </linearGradient>
    <radialGradient id="bushGrad" cx="35%" cy="28%" r="80%">
      <stop offset="0" stop-color="#4f9457"/>
      <stop offset="0.55" stop-color="#33703f"/>
      <stop offset="1" stop-color="#173b25"/>
    </radialGradient>
    <radialGradient id="capGrad" cx="34%" cy="24%" r="82%">
      <stop offset="0" stop-color="#f25a4c"/>
      <stop offset="0.45" stop-color="#dc3b32"/>
      <stop offset="1" stop-color="#9e2224"/>
    </radialGradient>
    <linearGradient id="stemGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0" stop-color="#e5cfa9"/>
      <stop offset="0.35" stop-color="#fff7e5"/>
      <stop offset="0.7" stop-color="#f4e5c6"/>
      <stop offset="1" stop-color="#d9c29b"/>
    </linearGradient>
  </defs>

  <rect width="{width}" height="720" fill="url(#sky)"/>
  <circle cx="{sun_x}" cy="300" r="310" fill="url(#sunGlow)"/>
  <circle cx="{sun_x}" cy="300" r="92" fill="#ffe8a3" opacity="0.95"/>

  <!-- Distant hills -->
  <path d="M0 470 Q{width*0.17:.0f} 380 {width*0.34:.0f} 450 Q{width*0.51:.0f} 390 {width*0.69:.0f} 460 Q{width*0.85:.0f} 400 {width} 470 L{width} 720 L0 720 Z" fill="#1c3a36" opacity="0.9"/>
  {''.join(tree_row1)}
  <path d="M0 565 Q{width*0.2:.0f} 500 {width*0.41:.0f} 560 Q{width*0.64:.0f} 500 {width*0.84:.0f} 560 Q{width*0.92:.0f} 540 {width} 560 L{width} 720 L0 720 Z" fill="#173128"/>
  {''.join(tree_row2)}

  <!-- Ground -->
  <path d="M0 575 Q{width*0.23:.0f} 540 {width*0.5:.0f} 565 Q{width*0.77:.0f} 590 {width} 550 L{width} 720 L0 720 Z" fill="url(#groundGrad)"/>
  {''.join(grass)}

  <!-- Big foreground bush and the hero mushroom, right of center -->
  <g transform="translate({bush_x} 360) scale(1.05)">
    <ellipse cx="190" cy="250" rx="230" ry="110" fill="#000000" opacity="0.35"/>
    <circle cx="185" cy="175" r="175" fill="#173b25"/>
    <circle cx="65" cy="200" r="105" fill="#1e4a2e"/>
    <circle cx="300" cy="195" r="112" fill="#1e4a2e"/>
    <circle cx="130" cy="85" r="108" fill="url(#bushGrad)"/>
    <circle cx="255" cy="100" r="112" fill="url(#bushGrad)"/>
    <circle cx="190" cy="165" r="112" fill="#265b36"/>
    <ellipse cx="190" cy="205" rx="85" ry="48" fill="#071710" opacity="0.75"/>

    <!-- Mushroom peeking out -->
    <g transform="translate(190 190) scale(1.35)">
      <ellipse cx="0" cy="14" rx="46" ry="15" fill="#000000" opacity="0.36"/>
      <ellipse cx="0" cy="18" rx="18" ry="8" fill="#e9d2aa"/>
      <path d="M-40 2 C-40 -48 -15 -74 20 -74 C55 -74 80 -48 80 2 C60 14 -20 14 -40 2 Z" fill="url(#capGrad)" transform="translate(-20 14)"/>
      <ellipse cx="0" cy="8" rx="43" ry="24" fill="#b62a27"/>
      <ellipse cx="0" cy="-4" rx="52" ry="42" fill="url(#capGrad)"/>
      <ellipse cx="-26" cy="-12" rx="17" ry="9" fill="#fff8ea" transform="rotate(-14 -26 -12)"/>
      <ellipse cx="4" cy="-25" rx="19" ry="12" fill="#fff8ea" transform="rotate(7 4 -25)"/>
      <ellipse cx="29" cy="-9" rx="15" ry="8" fill="#fff8ea" transform="rotate(18 29 -9)"/>
      <ellipse cx="39" cy="10" rx="8" ry="5" fill="#fff8ea"/>
      <ellipse cx="-8" cy="14" rx="10" ry="6" fill="#fff8ea"/>
      <path d="M-22 30 Q0 16 22 30 L20 62 Q0 71 -20 62 Z" fill="url(#stemGrad)"/>
      <ellipse cx="-14" cy="67" rx="20" ry="8" fill="#fff4de"/>
      <ellipse cx="-12" cy="48" rx="5" ry="6" fill="#2b2420"/>
      <ellipse cx="12" cy="48" rx="5" ry="6" fill="#2b2420"/>
      <circle cx="-13.5" cy="46" r="1.7" fill="#ffffff" opacity="0.9"/>
      <circle cx="10.5" cy="46" r="1.7" fill="#ffffff" opacity="0.9"/>
      <ellipse cx="-21" cy="56" rx="6" ry="3.6" fill="#ff8a8a" opacity="0.55"/>
      <ellipse cx="21" cy="56" rx="6" ry="3.6" fill="#ff8a8a" opacity="0.55"/>
      <path d="M-7 60 Q0 67 7 60" fill="none" stroke="#6b4034" stroke-width="3" stroke-linecap="round"/>
    </g>
  </g>

  <!-- Foreground framing -->
  <rect width="{width}" height="720" fill="url(#leftShade)"/>
  {''.join(fireflies)}
  <path d="M0 690 Q{width*0.25:.0f} 650 {width*0.5:.0f} 685 Q{width*0.75:.0f} 720 {width} 670 L{width} 720 L0 720 Z" fill="#0a1d15" opacity="0.92"/>
</svg>
"""


def main() -> None:
    save("tree_pine.svg", tree("pine", "#143a2a", "#235a3b", "#3a774c", "#67ac70", "#2f6e45"))
    save("tree_autumn.svg", tree("autumn", "#6a3a1a", "#9b5a25", "#c57d35", "#e7b35c", "#b26a2b"))
    save("tree_blue.svg", tree("blue", "#14383c", "#26595a", "#3c7b73", "#63b0a4", "#2d6a65"))
    save("bush.svg", bush())
    save("mushroom.svg", mushroom())
    save("leaves_cover.svg", leaves_cover())
    save("firefly.svg", firefly())
    save("friend_basket.svg", basket(True))
    save("basket_empty.svg", basket(False))
    save("friend.svg", friend())
    save("wild_mushroom.svg", wild_mushroom())
    save("tea_cup.svg", tea_cup())
    save("shot_glass.svg", shot_glass())
    save("stun_stars.svg", stun_stars())
    save("spore_smoke.svg", spore_smoke())
    save("forest_ground.svg", ground())
    (ROOT / "assets" / "ui").mkdir(parents=True, exist_ok=True)
    (ROOT / "assets" / "ui" / "menu_bg.svg").write_text(menu_bg(1280).strip() + "\n", encoding="utf-8")
    (ROOT / "assets" / "ui" / "menu_bg_wide.svg").write_text(menu_bg(1600).strip() + "\n", encoding="utf-8")
    save(
        "picker_mashik.svg",
        picker("mashik", "#5f2d4a", "#8f4b6f", "#b86f93", "#2f6b3f", "#4e9a5a", "#86c98c", "mashik"),
    )
    save(
        "picker_papushka.svg",
        picker("papushka", "#234c66", "#3c6f8f", "#5c93b5", "#5f3a1c", "#8f5a35", "#bd8350", "papushka"),
    )
    save(
        "picker_drug_papushki.svg",
        picker("drug_papushki", "#642925", "#8f3f3a", "#b85a51", "#28573a", "#3f7a52", "#67a676", "drug_papushki"),
    )
    print("sprites written to", OUT)


if __name__ == "__main__":
    main()
