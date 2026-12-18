#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "$script_dir/.." && pwd)"

lcov_file="$repo_root/coverage/lcov.info"
output_file="$repo_root/docs/coverage_badge.svg"

if [[ "${1:-}" == "--help" ]]; then
    printf 'Usage: %s [lcov.info] [output.svg]\n' "$0"
    printf 'Generate a Shields-style SVG coverage badge from an LCOV report\n'
    printf '(filtering to handwritten app files under lib/).\n'
    exit 0
fi

if (($# >= 1)); then
    lcov_file="$1"
fi
if (($# >= 2)); then
    output_file="$2"
fi

python3 - "$lcov_file" "$output_file" <<'PY'
import re
import sys
from pathlib import Path

lcov_path = Path(sys.argv[1])
out_path = Path(sys.argv[2])

if not lcov_path.is_file():
    raise SystemExit(
        f"{lcov_path} not found. Run 'flutter test --coverage' first."
    )

generated_pattern = re.compile(
    r"(\.g\.dart$|\.freezed\.dart$|\.drift\.dart$|\.jni\.dart$"
    r"|^lib/gen/|^lib/.*/gen/)"
)

total_lf = 0
total_lh = 0
current_sf = None
lf = 0
lh = 0

for line in lcov_path.read_text(encoding="utf-8").splitlines():
    if line.startswith("SF:"):
        current_sf = line[3:].replace("\\", "/")
        lf = 0
        lh = 0
    elif line.startswith("LF:"):
        lf = int(line[3:])
    elif line.startswith("LH:"):
        lh = int(line[3:])
    elif line == "end_of_record" and current_sf is not None:
        if current_sf.startswith("lib/") and not generated_pattern.search(
            current_sf
        ):
            total_lf += lf
            total_lh += lh
        current_sf = None

pct = (100.0 * total_lh / total_lf) if total_lf > 0 else 0.0
value_text = f"{pct:.1f}%"

if pct >= 90:
    color = "#4c1"
elif pct >= 80:
    color = "#97ca00"
elif pct >= 70:
    color = "#a4a61d"
elif pct >= 60:
    color = "#dfb317"
elif pct >= 50:
    color = "#fe7d37"
else:
    color = "#e05d44"

label = "coverage"
label_width = 61
value_width = max(43, 10 + len(value_text) * 7)
total_width = label_width + value_width
label_x = int(round((label_width / 2.0) * 10))
value_x = int(round((label_width + value_width / 2.0) * 10))
label_text_len = (label_width - 10) * 10
value_text_len = (value_width - 10) * 10

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{total_width}" height="20" role="img" aria-label="{label}: {value_text}">
  <title>{label}: {value_text}</title>
  <linearGradient id="s" x2="0" y2="100%">
    <stop offset="0" stop-color="#bbb" stop-opacity=".1"/>
    <stop offset="1" stop-opacity=".1"/>
  </linearGradient>
  <clipPath id="r">
    <rect width="{total_width}" height="20" rx="3" fill="#fff"/>
  </clipPath>
  <g clip-path="url(#r)">
    <rect width="{label_width}" height="20" fill="#555"/>
    <rect x="{label_width}" width="{value_width}" height="20" fill="{color}"/>
    <rect width="{total_width}" height="20" fill="url(#s)"/>
  </g>
  <g fill="#fff" text-anchor="middle" font-family="Verdana,Geneva,DejaVu Sans,sans-serif" text-rendering="geometricPrecision" font-size="110">
    <text aria-hidden="true" x="{label_x}" y="150" fill="#010101" fill-opacity=".3" transform="scale(.1)" textLength="{label_text_len}">{label}</text>
    <text x="{label_x}" y="140" transform="scale(.1)" fill="#fff" textLength="{label_text_len}">{label}</text>
    <text aria-hidden="true" x="{value_x}" y="150" fill="#010101" fill-opacity=".3" transform="scale(.1)" textLength="{value_text_len}">{value_text}</text>
    <text x="{value_x}" y="140" transform="scale(.1)" fill="#fff" textLength="{value_text_len}">{value_text}</text>
  </g>
</svg>
'''

out_path.parent.mkdir(parents=True, exist_ok=True)
out_path.write_text(svg, encoding="utf-8")
print(f"Generated {out_path} ({label}: {value_text}, {total_lh}/{total_lf} lines)")
PY
