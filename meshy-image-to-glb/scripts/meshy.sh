#!/usr/bin/env bash
# meshy.sh — convert an image to a GLB with Meshy AI.
# Pipeline: image-to-3d -> remesh -> [rigging] -> download -> [compress].
# bash 3.2 safe (macOS). Deps: curl, python3; --compress also needs npx (@gltf-transform/cli).
set -u

API="https://api.meshy.ai/openapi/v1"
API2="https://api.meshy.ai/openapi/v2"
MODE="static"; IMG=""; OUT=""; POLY=""; HEIGHT="1.8"
TEXTURE="true"; COMPRESS="false"; TEXSIZE="1024"; KEY="${MESHY_KEY:-}"

usage() {
  cat <<'EOF'
Usage: meshy.sh --image <file> --out <file.glb> [options]

  --mode static|rigged   static = props/NPCs (no skeleton);
                         rigged = characters with walk+run clips   (default: static)
  --polycount N          remesh target tris  (default: rigged 20000, static 10000)
  --height M             rigged only: character height in metres   (default: 1.8)
  --no-texture           skip PBR texturing (faster, untextured)
  --compress             post-process with gltf-transform (quantize + webp), ~10-30x smaller
  --texture-size N       with --compress: max texture px           (default: 1024)
  --key KEY              Meshy API key (or set MESHY_KEY env)

Env: MESHY_KEY    Examples: see the skill's SKILL.md
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --image) IMG="$2"; shift 2;;
    --out) OUT="$2"; shift 2;;
    --mode) MODE="$2"; shift 2;;
    --polycount) POLY="$2"; shift 2;;
    --height) HEIGHT="$2"; shift 2;;
    --no-texture) TEXTURE="false"; shift;;
    --compress) COMPRESS="true"; shift;;
    --texture-size) TEXSIZE="$2"; shift 2;;
    --key) KEY="$2"; shift 2;;
    -h|--help) usage; exit 0;;
    *) echo "meshy.sh: unknown arg: $1" >&2; usage; exit 2;;
  esac
done

# ---- validate ----
[ -z "$KEY" ] && { echo "ERROR: no API key (set MESHY_KEY or pass --key)" >&2; exit 1; }
[ -z "$IMG" ] && { echo "ERROR: --image is required" >&2; exit 1; }
[ -z "$OUT" ] && { echo "ERROR: --out is required" >&2; exit 1; }
[ -f "$IMG" ] || { echo "ERROR: image not found: $IMG" >&2; exit 1; }
[ "$MODE" = "static" ] || [ "$MODE" = "rigged" ] || { echo "ERROR: --mode must be static|rigged" >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "ERROR: curl is required" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "ERROR: python3 is required" >&2; exit 1; }
if [ -z "$POLY" ]; then [ "$MODE" = "rigged" ] && POLY=20000 || POLY=10000; fi

mkdir -p "$(dirname "$OUT")"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# ---- helpers: curl for HTTP, python3 for JSON ----
result_id() { python3 -c 'import json,sys
try: print(json.load(sys.stdin).get("result",""))
except Exception: print("")'; }

poll() { # <endpoint> <id> [base]  -> 0 on SUCCEEDED, writes final json to $TMP/poll.json
  ep="$1"; id="$2"; base="${3:-$API}"; i=0; st=""
  while [ "$i" -lt 200 ]; do
    curl -s -H "Authorization: Bearer $KEY" "$base/$ep/$id" -o "$TMP/poll.json"
    st="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("status",""))' "$TMP/poll.json" 2>/dev/null)"
    pr="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("progress",0))' "$TMP/poll.json" 2>/dev/null)"
    printf "\r    %s: %s %s%%        " "$ep" "${st:-?}" "${pr:-0}" >&2
    [ "$st" = "SUCCEEDED" ] && { printf "\n" >&2; return 0; }
    case "$st" in
      FAILED|CANCELED|EXPIRED) printf "\n" >&2; echo "    $ep $st" >&2; cat "$TMP/poll.json" >&2; return 1;;
    esac
    i=$((i + 1)); sleep 8
  done
  printf "\n" >&2; echo "    $ep timed out" >&2; return 1
}

# ---- 1. image-to-3d ----
echo "[1/5] image-to-3d  ($IMG)" >&2
python3 - "$IMG" "$TEXTURE" > "$TMP/body.json" <<'PY'
import sys, base64, json, mimetypes
img, tex = sys.argv[1], (sys.argv[2] == "true")
mime = mimetypes.guess_type(img)[0] or "image/png"
data = base64.b64encode(open(img, "rb").read()).decode()
print(json.dumps({
    "image_url": f"data:{mime};base64,{data}",
    "should_texture": tex,
    "topology": "triangle",
    "target_polycount": 30000,
    "model_type": "standard",
    "target_formats": ["glb"],
}))
PY
ID="$(curl -s -X POST "$API/image-to-3d" -H "Authorization: Bearer $KEY" \
       -H "Content-Type: application/json" -d @"$TMP/body.json" | result_id)"
[ -z "$ID" ] && { echo "ERROR: image-to-3d submit failed (check key/quota)" >&2; exit 1; }
poll image-to-3d "$ID" || exit 1

# ---- 2. remesh (v1): reduce faces under the 300k rig limit so the model can be rigged.
# NOTE: there is NO /openapi/v2/remesh route (the rigging error message that suggests it is
# wrong — GET v2/remesh returns NoMatchingRoute). v1 remesh works and rigging accepts its task. ----
echo "[2/5] remesh  (target $POLY tris)" >&2
RID="$(curl -s -X POST "$API/remesh" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
        -d "{\"input_task_id\":\"$ID\",\"target_formats\":[\"glb\"],\"topology\":\"triangle\",\"target_polycount\":$POLY}" \
        | result_id)"
[ -z "$RID" ] && { echo "ERROR: remesh submit failed" >&2; exit 1; }
poll remesh "$RID" || exit 1
FINAL_EP="remesh"; FINAL_ID="$RID"; FINAL_BASE="$API"

# ---- 3. rigging (characters only): rig the remesh task (<=300k faces).
# REQUIRES a front-facing, full-body A/T-pose source image. A back/side or action pose
# (e.g. running) makes pose estimation fail: "Pose estimation failed, please provide a valid model". ----
if [ "$MODE" = "rigged" ]; then
  echo "[3/5] rigging  (height ${HEIGHT}m, adds walk+run)" >&2
  GID="$(curl -s -X POST "$API/rigging" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
          -d "{\"input_task_id\":\"$RID\",\"height_meters\":$HEIGHT}" | result_id)"
  [ -z "$GID" ] && { echo "ERROR: rigging submit failed" >&2; exit 1; }
  poll rigging "$GID" || exit 1
  FINAL_EP="rigging"; FINAL_ID="$GID"; FINAL_BASE="$API"
else
  echo "[3/5] rigging  (skipped — static mode)" >&2
fi

# ---- 4. pick best GLB url (prefer animated run/walk) & download ----
echo "[4/5] download" >&2
curl -s -H "Authorization: Bearer $KEY" "${FINAL_BASE:-$API}/$FINAL_EP/$FINAL_ID" -o "$TMP/final.json"
URL="$(python3 - "$TMP/final.json" <<'PY'
import sys, json
d = json.load(open(sys.argv[1]))
found = []
def walk(o, p=""):
    if isinstance(o, dict):
        for k, v in o.items(): walk(v, p + "/" + k)
    elif isinstance(o, list):
        for i, v in enumerate(o): walk(v, f"{p}[{i}]")
    elif isinstance(o, str) and o.lower().startswith("http") and ".glb" in o.lower():
        found.append((p.lower() + " " + o.lower(), o))  # score on json path + url filename
walk(d)
# prefer an animated clip (run > walk > anim) named in either the json path or the url
found.sort(key=lambda pu: ("run" in pu[0]) * 4 + ("walk" in pu[0]) * 2 + ("anim" in pu[0]), reverse=True)
print(found[0][1] if found else "")
PY
)"
[ -z "$URL" ] && { echo "ERROR: no GLB url found in $FINAL_EP result" >&2; exit 1; }
curl -s -o "$OUT" "$URL" || { echo "ERROR: download failed" >&2; exit 1; }
BYTES="$(wc -c < "$OUT" | tr -d ' ')"
echo "    saved $OUT ($BYTES bytes)" >&2

# ---- 5. optional compression ----
if [ "$COMPRESS" = "true" ]; then
  if command -v npx >/dev/null 2>&1; then
    echo "[5/5] compress  (quantize + webp ${TEXSIZE}px)" >&2
    if npx -y @gltf-transform/cli@4 optimize "$OUT" "$OUT" \
         --compress quantize --texture-compress webp --texture-size "$TEXSIZE" >&2; then
      echo "    compressed -> $(wc -c < "$OUT" | tr -d ' ') bytes" >&2
    else
      echo "    WARN: compress failed, kept uncompressed GLB" >&2
    fi
  else
    echo "[5/5] compress  (skipped — npx not found)" >&2
  fi
else
  echo "[5/5] compress  (skipped — pass --compress to enable)" >&2
fi

echo "DONE: $OUT"
