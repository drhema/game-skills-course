#!/usr/bin/env bash
# meshy_text.sh — text prompt -> static GLB prop with Meshy AI (text-to-3d v2).
# Flow: preview (geometry) -> refine (texture) -> download -> [compress].
# For STATIC props/decor only (no skeleton). For rigged characters use meshy.sh.
# bash 3.2 safe (macOS). Deps: curl, python3; --compress also needs npx (@gltf-transform/cli).
set -u

API2="https://api.meshy.ai/openapi/v2"
PROMPT=""; OUT=""; POLY="10000"; ARTSTYLE="realistic"; NEG="low quality, low poly, blurry, ugly, deformed"
COMPRESS="false"; TEXSIZE="1024"; KEY="${MESHY_KEY:-}"

usage() {
  cat <<'EOF'
Usage: meshy_text.sh --prompt "<text>" --out <file.glb> [options]

  --prompt TEXT       what to generate (one centered object; say "single object, plain background")
  --polycount N       refine target tris                          (default: 10000)
  --art-style S       realistic | sculpture                       (default: realistic)
  --negative TEXT     negative prompt
  --compress          post-process with gltf-transform (quantize + webp)
  --texture-size N    with --compress: max texture px             (default: 1024)
  --key KEY           Meshy API key (or set MESHY_KEY env)
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --prompt) PROMPT="$2"; shift 2;;
    --out) OUT="$2"; shift 2;;
    --polycount) POLY="$2"; shift 2;;
    --art-style) ARTSTYLE="$2"; shift 2;;
    --negative) NEG="$2"; shift 2;;
    --compress) COMPRESS="true"; shift;;
    --texture-size) TEXSIZE="$2"; shift 2;;
    --key) KEY="$2"; shift 2;;
    -h|--help) usage; exit 0;;
    *) echo "meshy_text.sh: unknown arg: $1" >&2; usage; exit 2;;
  esac
done

[ -z "$KEY" ] && { echo "ERROR: no API key (set MESHY_KEY or pass --key)" >&2; exit 1; }
[ -z "$PROMPT" ] && { echo "ERROR: --prompt is required" >&2; exit 1; }
[ -z "$OUT" ] && { echo "ERROR: --out is required" >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "ERROR: curl is required" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "ERROR: python3 is required" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

result_id() { python3 -c 'import json,sys
try: print(json.load(sys.stdin).get("result",""))
except Exception: print("")'; }

poll() { # <id>  -> 0 on SUCCEEDED; writes json to $TMP/poll.json
  id="$1"; i=0; st=""
  while [ "$i" -lt 200 ]; do
    curl -s -H "Authorization: Bearer $KEY" "$API2/text-to-3d/$id" -o "$TMP/poll.json"
    st="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("status",""))' "$TMP/poll.json" 2>/dev/null)"
    pr="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("progress",0))' "$TMP/poll.json" 2>/dev/null)"
    printf "\r    %s %s%%        " "${st:-?}" "${pr:-0}" >&2
    [ "$st" = "SUCCEEDED" ] && { printf "\n" >&2; return 0; }
    case "$st" in
      FAILED|CANCELED|EXPIRED) printf "\n" >&2; echo "    $st" >&2; cat "$TMP/poll.json" >&2; return 1;;
    esac
    i=$((i + 1)); sleep 8
  done
  printf "\n" >&2; echo "    timed out" >&2; return 1
}

# ---- 1. preview (geometry) ----
echo "[1/3] text-to-3d preview" >&2
python3 - "$PROMPT" "$ARTSTYLE" "$NEG" > "$TMP/prev.json" <<'PY'
import sys, json
print(json.dumps({
    "mode": "preview",
    "prompt": sys.argv[1],
    "art_style": sys.argv[2],
    "negative_prompt": sys.argv[3],
    "topology": "triangle",
    "target_polycount": 30000,
    "should_remesh": True,
}))
PY
PID="$(curl -s -X POST "$API2/text-to-3d" -H "Authorization: Bearer $KEY" \
        -H "Content-Type: application/json" -d @"$TMP/prev.json" | result_id)"
[ -z "$PID" ] && { echo "ERROR: preview submit failed (check key/quota)" >&2; exit 1; }
poll "$PID" || exit 1

# ---- 2. refine (texture) ----
echo "[2/3] text-to-3d refine (texture)" >&2
RID="$(curl -s -X POST "$API2/text-to-3d" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
        -d "{\"mode\":\"refine\",\"preview_task_id\":\"$PID\",\"enable_pbr\":true}" | result_id)"
[ -z "$RID" ] && { echo "ERROR: refine submit failed" >&2; exit 1; }
poll "$RID" || exit 1

# ---- 3. download GLB ----
echo "[3/3] download" >&2
curl -s -H "Authorization: Bearer $KEY" "$API2/text-to-3d/$RID" -o "$TMP/final.json"
URL="$(python3 - "$TMP/final.json" <<'PY'
import sys, json
d = json.load(open(sys.argv[1]))
print(d.get("model_urls", {}).get("glb", ""))
PY
)"
[ -z "$URL" ] && { echo "ERROR: no GLB url in refine result" >&2; exit 1; }
curl -s -o "$OUT" "$URL" || { echo "ERROR: download failed" >&2; exit 1; }
echo "    saved $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)" >&2

if [ "$COMPRESS" = "true" ] && command -v npx >/dev/null 2>&1; then
  echo "[+] compress (quantize + webp ${TEXSIZE}px)" >&2
  npx -y @gltf-transform/cli@4 optimize "$OUT" "$OUT" \
    --compress quantize --texture-compress webp --texture-size "$TEXSIZE" >&2 \
    && echo "    compressed -> $(wc -c < "$OUT" | tr -d ' ') bytes" >&2 \
    || echo "    WARN: compress failed, kept uncompressed" >&2
fi

echo "DONE: $OUT"
