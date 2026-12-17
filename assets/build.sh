#!/usr/bin/env bash
# Usage: ./build.sh [path/to/Web437_IBM_VGA_8x16.woff]
set -euo pipefail
cd "$(dirname "$0")"
FONT_FILE=${1:-../../../haiiro/themes/haiiro-design-system/project/fonts/Web437_IBM_VGA_8x16.woff}
FONT=$(base64 -w0 "$FONT_FILE")
LOGO=$(base64 -w0 logo.png)
LABEL='fish: ~/Kex1016'

# open <height> <alt>: svg start, font, ink classes, page background
open() {
  cat <<S
<svg xml:space="preserve" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="800" height="$1" viewBox="0 0 800 $1" $( [[ -n $2 ]] && echo "role=\"img\" aria-label=\"$2\"" || echo 'aria-hidden="true"' )>
  <style>
    @font-face { font-family: "IBM"; src: url(data:font/woff;base64,$FONT) format("woff"); }
    text { white-space: pre; font-family: "IBM", "Unifont", monospace; font-size: 16px; fill: #e0def4; }
    .c1 { fill: #6e6a86; } .c2 { fill: #eb6f92; } .c3 { fill: #f6c177; } .c4 { fill: #ebbcba; }
    .c5 { fill: #31748f; } .c6 { fill: #9ccfd8; } .c7 { fill: #c4a7e7; } .sub { fill: #908caa; }
    .big { font-size: 32px; }
  </style>
  <rect width="800" height="$1" fill="#191724"/>
S
}

# frame <height> <top 0|1> <bottom 0|1>
frame() {
  local h=$1 t=$2 b=$3
  local s0=0 s1=$h o0=-10 o1=$((h+10)) i0=-10 i1=$((h+10))
  (( t )) && { s0=16; o0=17; i0=20; }
  (( b )) && { s1=$((h-16)); o1=$((h-17)); i1=$((h-20)); }
  cat <<S
  <rect x="24" y="$s0" width="752" height="$((s1-s0))" fill="#1f1d2e"/>
  <rect x="25" y="$o0" width="750" height="$((o1-o0))" fill="none" stroke="#31748f" stroke-width="2"/>
  <rect x="28" y="$i0" width="744" height="$((i1-i0))" fill="none" stroke="#31748f" stroke-width="2"/>
S
  (( t )) && echo "  <rect x=\"48\" y=\"14\" width=\"$(( (${#LABEL}+2)*8 ))\" height=\"16\" fill=\"#1f1d2e\"/><text x=\"56\" y=\"27\">$LABEL</text>"
  return 0
}

# prompt <y> <path> <command> <arg>
prompt() { echo "  <text x=\"56\" y=\"$1\"><tspan class=\"c2\">@</tspan> <tspan class=\"c6\">$2</tspan> <tspan class=\"c4\">»</tspan> <tspan class=\"c3\">$3</tspan> <tspan class=\"c7\">$4</tspan></text>"; }
narr() { echo "  <text x=\"56\" y=\"$1\" class=\"c4\">$2</text>"; }

# s01: top of the window, logo and greeting
{ open 208 "fish: ~/Kex1016. @ ~ » cat hello.md. cakes, aka kex, aka david. The computer hums. It seems to be glad you stopped by."
  frame 208 1 0
  cat <<S
  <image x="56" y="56" width="128" height="128" xlink:href="data:image/png;base64,$LOGO" style="image-rendering: pixelated"/>
  <rect x="55" y="55" width="130" height="130" fill="none" stroke="#31748f" stroke-width="2"/>
  <text x="216" y="74"><tspan class="c2">@</tspan> <tspan class="c6">~</tspan> <tspan class="c4">»</tspan> <tspan class="c3">cat</tspan> <tspan class="c7">hello.md</tspan></text>
  <text x="216" y="122" class="big c5">cakes</text>
  <text x="216" y="154" class="c1">aka kex, aka david</text>
  <text x="216" y="186" class="c4">The computer hums. It seems to be glad you stopped by.</text>
</svg>
S
} > s01-top.svg

# s02: about text and the sheet
ABOUT="Hello. I'm cakes, or Kex, or David. I'm a 24 year old Linux nerd who's very interested in IT and coding. JS/TS are my go-to languages, so most of my projects are written in them, but I'm planning on making some in many more. Eventually I will also contribute to other projects. Eventually."
mapfile -t LINES < <(printf '%s' "$ABOUT" | fold -s -w 84 | sed 's/ *$//')
ROWS=(
  "name|<tspan class=\"c5\">cakes</tspan> <tspan class=\"sub\">(kex, david)</tspan>"
  "level|24"
  "class|nix wizard apprentice"
  "focus|it, coding, security"
  "main|<tspan class=\"c6\">typescript</tspan>, <tspan class=\"c6\">javascript</tspan>, <tspan class=\"c6\">rust</tspan>"
  "home|<tspan class=\"c6\">haiiro.moe</tspan>"
)
H=$(( 8 + 24 * (2 + 1 + ${#LINES[@]} + 1 + 1 + ${#ROWS[@]}) + 8 ))
{ open $H "@ ~/about » cat details.md. The computer hums. A small window opens. $ABOUT whoami. name: cakes (kex, david). level: 23. class: university student. focus: it, coding. main: typescript, javascript. home: haiiro.moe"
  frame $H 0 0
  y=28; prompt $y '~/about' cat details.md; y=$((y+24)); narr $y 'The computer hums. A small window opens.'; y=$((y+48))
  for l in "${LINES[@]}"; do echo "  <text x=\"56\" y=\"$y\">${l//&/&amp;}</text>"; y=$((y+24)); done
  y=$((y+24)); echo "  <text x=\"56\" y=\"$y\" class=\"c3\">whoami</text>"; y=$((y+24))
  for r in "${ROWS[@]}"; do echo "  <text x=\"72\" y=\"$y\" class=\"c1\">${r%%|*}</text><text x=\"152\" y=\"$y\">${r#*|}</text>"; y=$((y+24)); done
  echo "</svg>"; } > s02-about.svg

# divider
rule() {
  { open 32 ""; frame 32 0 0
    cat <<S
  <defs><pattern id="d" width="8" height="8" patternUnits="userSpaceOnUse">
    <rect width="4" height="4" fill="#6e6a86"/><rect x="4" y="4" width="4" height="4" fill="#6e6a86"/></pattern></defs>
  <rect x="56" y="12" width="688" height="8" fill="url(#d)" shape-rendering="crispEdges"/>
</svg>
S
  } > "$1"
}
rule s03-rule.svg; rule s08-rule.svg

# s04: links heading
{ open 56 "@ ~/links » ls. Three doors. None of them are locked."; frame 56 0 0
  prompt 28 '~/links' ls ''; narr 52 'Three doors. None of them are locked.'; echo "</svg>"; } > s04-links.svg

# s05-s06...: one slice per link so each is its own clickable row
link() { # file name note
  { open 24 "$2, $3"; frame 24 0 0
    echo "  <text x=\"72\" y=\"17\"><tspan class=\"c4\">»</tspan> <tspan class=\"c6\">$2</tspan>  <tspan class=\"c1\">$3</tspan></text></svg>"; } > "$1"
}
link s05-link-1-haiiro.svg 'haiiro.moe' 'my corner of the internet'
link s06-link-2-anilist.svg 'anilist' "what I'm watching and reading"
link s07-link-3-twitter.svg 'twitter' '@cakeswastaken'

# s08: tools
GROUPS_=(
  "languages|typescript javascript python java rust c++ bash"
  "web|node.js react html5 css3"
  "editors|vscode neovim emacs"
  "systems|nixos|arch linux|linux|macos"
)
H=$(( 64 + ${#GROUPS_[@]} * 36 + 4 ))
{ open $H "@ ~/tools » cat stack.md. The shelves are full. Some of it is used daily, some of it only on weekends. languages: typescript, javascript, python, java, rust, c++, bash. web: node.js, react, html5, css3. editors: vscode, neovim, emacs. systems: nixos, arch linux, linux, windows."
  frame $H 0 0
  prompt 28 '~/tools' cat stack.md; narr 52 'The shelves are full. Some of it is used daily, some of it only on weekends.'
  y=72
  for g in "${GROUPS_[@]}"; do k=${g%%|*}; items=${g#*|}
    echo "  <text x=\"72\" y=\"$((y+17))\" class=\"c1\">$k</text>"; x=184
    if [[ $items == *"|"* ]]; then IFS='|' read -ra arr <<<"$items"; else read -ra arr <<<"$items"; fi
    for it in "${arr[@]}"; do w=$(( ${#it} * 8 + 16 ))
      echo "  <rect x=\"$x.5\" y=\"$y.5\" width=\"$((w-1))\" height=\"23\" fill=\"none\" stroke=\"#6e6a86\"/><text x=\"$((x+8))\" y=\"$((y+17))\">$it</text>"; x=$((x+w+8)); done
    y=$((y+36)); done
  echo "</svg>"; } > s09-tools.svg

# s09: bottom of the window
{ open 56 "haiiro.moe/~cakes"; frame 56 0 1
  echo "  <text x=\"400\" y=\"24\" text-anchor=\"middle\"><tspan class=\"c1\">☼</tspan> <tspan class=\"c5\">haiiro</tspan> <tspan class=\"c1\">☼</tspan></text></svg>"; } > s10-bottom.svg

# blog heading (sits under the window, above the generated list)
{ open 64 "@ ~/blog » cat recent.md. The computer prints a short list. It seems to be updated every hour."
  prompt 34 '~/blog' cat recent.md; narr 58 'The computer prints a short list. It seems to be updated every hour.'
  echo "</svg>"; } > blog.svg
sed -i 's/x="56" y="\(34\|58\)"/x="24" y="\1"/' blog.svg
