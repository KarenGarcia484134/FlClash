#!/usr/bin/env bash
set -euo pipefail

TAG=""
DIST_DIR=""
REPO="${GITHUB_REPOSITORY:-}"
SKIP_NOTES=0

usage() {
  cat <<'EOF'
Usage: tool/attach_release_assets.sh --tag vX.Y.Z --dir <dist_dir> [--repo owner/name] [--skip-notes]
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag)
      TAG="${2:-}"
      shift 2
      ;;
    --dir)
      DIST_DIR="${2:-}"
      shift 2
      ;;
    --repo)
      REPO="${2:-}"
      shift 2
      ;;
    --skip-notes)
      SKIP_NOTES=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 64
      ;;
  esac
done

if [[ -z "$TAG" || -z "$DIST_DIR" ]]; then
  echo "error: --tag and --dir are required" >&2
  usage >&2
  exit 64
fi

if [[ ! -f "$DIST_DIR/manifest.json" ]]; then
  echo "error: $DIST_DIR/manifest.json not found" >&2
  exit 1
fi

for cmd in curl jq awk sort; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "error: required command not found: $cmd" >&2
    exit 1
  }
done

resolve_repo() {
  if [[ -n "$REPO" ]]; then
    printf '%s\n' "$REPO"
    return
  fi
  local url
  url="$(git remote get-url origin 2>/dev/null || true)"
  if [[ "$url" =~ github\.com[:/]([^/]+/[^/.]+)(\.git)?$ ]]; then
    printf '%s\n' "${BASH_REMATCH[1]}"
    return
  fi
  echo "error: could not determine GitHub repository; pass --repo owner/name" >&2
  exit 1
}

resolve_token() {
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    printf '%s' "$GITHUB_TOKEN"
    return
  fi
  if [[ -n "${GH_TOKEN:-}" ]]; then
    printf '%s' "$GH_TOKEN"
    return
  fi
  local cred_out token
  cred_out="$(printf 'protocol=https\nhost=github.com\n\n' | git credential fill 2>/dev/null || true)"
  token="$(printf '%s\n' "$cred_out" | sed -n 's/^password=//p' | head -n 1)"
  if [[ -n "$token" ]]; then
    printf '%s' "$token"
    return
  fi
  echo "error: set GITHUB_TOKEN or GH_TOKEN, or configure git credentials for github.com" >&2
  exit 1
}

calc_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

merge_checksum_file() {
  local existing="$1"
  local updates="$2"
  local output="$3"
  awk '
    { sub(/\r$/, "") }
    NR == FNR {
      name = $0
      sub(/^[^[:space:]]+[[:space:]]+\*?/, "", name)
      if (name != "") seen[name] = 1
      next
    }
    {
      name = $0
      sub(/^[^[:space:]]+[[:space:]]+\*?/, "", name)
      if (name != "" && !(name in seen)) print
    }
  ' "$updates" "$existing" > "${output}.tmp"
  cat "$updates" >> "${output}.tmp"
  LC_ALL=C sort -k2,2 "${output}.tmp" > "$output"
  rm -f "${output}.tmp"
}

REPO="$(resolve_repo)"
TOKEN="$(resolve_token)"

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

CURL_AUTH_CFG="$TMP_DIR/curl-auth.cfg"
umask 077
printf 'header = "Authorization: Bearer %s"\n' "$TOKEN" > "$CURL_AUTH_CFG"
unset TOKEN

api_get() {
  curl -fsSL --retry 3 --retry-delay 2 \
    -K "$CURL_AUTH_CFG" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "$1"
}

api_download_asset() {
  local url="$1"
  local out="$2"
  curl -fsSL --retry 3 --retry-delay 2 \
    -K "$CURL_AUTH_CFG" \
    -H "Accept: application/octet-stream" \
    -o "$out" \
    "$url"
}

api_delete_asset() {
  local asset_id="$1"
  curl -fsSL --retry 3 --retry-delay 2 \
    -X DELETE \
    -K "$CURL_AUTH_CFG" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "https://api.github.com/repos/${REPO}/releases/assets/${asset_id}" >/dev/null
}

upload_asset() {
  local release_json="$1"
  local release_id="$2"
  local file_path="$3"
  local asset_name="$4"
  local existing_id encoded
  existing_id="$(jq -r --arg name "$asset_name" '.assets[]? | select(.name == $name) | .id' "$release_json" | head -n 1)"
  if [[ -n "$existing_id" ]]; then
    echo "Replacing existing asset: $asset_name"
    api_delete_asset "$existing_id"
  fi
  encoded="$(jq -rn --arg v "$asset_name" '$v | @uri')"
  echo "Uploading asset: $asset_name"
  curl -fsSL --retry 3 --retry-delay 3 \
    -X POST \
    -K "$CURL_AUTH_CFG" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    -H "Content-Type: application/octet-stream" \
    --data-binary "@${file_path}" \
    "https://uploads.github.com/repos/${REPO}/releases/${release_id}/assets?name=${encoded}" >/dev/null
}

STAGE_DIR="$TMP_DIR/stage"
mkdir -p "$STAGE_DIR"

OFFICIAL_UPDATES="$TMP_DIR/official.sums"
DEV_UPDATES="$TMP_DIR/dev.sums"
ALL_UPDATES="$TMP_DIR/all.sums"
: > "$OFFICIAL_UPDATES"
: > "$DEV_UPDATES"
: > "$ALL_UPDATES"

DATA_FILES=()
RELEASE_VERSION=""

while IFS=$'\t' read -r name sha version os arch form; do
  src="$DIST_DIR/$name"
  if [[ ! -f "$src" ]]; then
    echo "error: missing artifact listed in manifest: $src" >&2
    exit 1
  fi
  actual_sha="$(calc_sha256 "$src")"
  if [[ "$actual_sha" != "$sha" ]]; then
    echo "error: sha256 mismatch for $name (manifest=$sha actual=$actual_sha)" >&2
    exit 1
  fi
  if [[ -z "$RELEASE_VERSION" ]]; then
    RELEASE_VERSION="$version"
  elif [[ "$RELEASE_VERSION" != "$version" ]]; then
    echo "error: mixed artifact versions in manifest: $RELEASE_VERSION vs $version" >&2
    exit 1
  fi

  cp -f "$src" "$STAGE_DIR/$name"
  DATA_FILES+=("$name")
  printf '%s  %s\n' "$sha" "$name" >> "$OFFICIAL_UPDATES"
  printf '%s  %s\n' "$sha" "$name" >> "$ALL_UPDATES"

  dev_compat=0
  case "$os/$arch/$form" in
    android/arm64/|android/armv7/|android/amd64/|windows/amd64/setup|macos/arm64/|macos/amd64/)
      dev_compat=1
      ;;
  esac
  if [[ "$dev_compat" -eq 1 && "$name" == FlClash-* && "$name" != FlClash-dev-* ]]; then
    dev_name="FlClash-dev-${name#FlClash-}"
    cp -f "$src" "$STAGE_DIR/$dev_name"
    DATA_FILES+=("$dev_name")
    printf '%s  %s\n' "$sha" "$dev_name" >> "$DEV_UPDATES"
    printf '%s  %s\n' "$sha" "$dev_name" >> "$ALL_UPDATES"
  fi
done < <(jq -r '.artifacts[] | [.name, .sha256, .version, .os, .arch, (.form // "")] | @tsv' "$DIST_DIR/manifest.json")

if [[ ${#DATA_FILES[@]} -eq 0 || -z "$RELEASE_VERSION" ]]; then
  echo "error: no artifacts found in $DIST_DIR/manifest.json" >&2
  exit 1
fi

RELEASE_JSON="$TMP_DIR/release.json"
echo "Fetching release ${REPO}@${TAG}..."
api_get "https://api.github.com/repos/${REPO}/releases/tags/${TAG}" > "$RELEASE_JSON"

RELEASE_ID="$(jq -r '.id' "$RELEASE_JSON")"
IS_PRERELEASE="$(jq -r '.prerelease' "$RELEASE_JSON")"
if [[ -z "$RELEASE_ID" || "$RELEASE_ID" == "null" ]]; then
  echo "error: release ${TAG} not found in ${REPO}" >&2
  exit 1
fi

OFFICIAL_SUMS_NAME="FlClash-${RELEASE_VERSION}-SHA256SUMS"
DEV_SUMS_NAME="FlClash-dev-${RELEASE_VERSION}-SHA256SUMS"

download_existing_if_present() {
  local asset_name="$1"
  local dest="$2"
  local url
  url="$(jq -r --arg name "$asset_name" '.assets[]? | select(.name == $name) | .url' "$RELEASE_JSON" | head -n 1)"
  if [[ -z "$url" ]]; then
    return 0
  fi
  api_download_asset "$url" "$dest"
}

REMOTE_OFFICIAL="$TMP_DIR/remote-official.sums"
REMOTE_DEV="$TMP_DIR/remote-dev.sums"
REMOTE_ALL="$TMP_DIR/remote-all.sums"
REMOTE_MANIFEST="$TMP_DIR/remote-manifest.json"
: > "$REMOTE_OFFICIAL"
: > "$REMOTE_DEV"
: > "$REMOTE_ALL"
printf '{"artifacts":[]}\n' > "$REMOTE_MANIFEST"

download_existing_if_present "$OFFICIAL_SUMS_NAME" "$REMOTE_OFFICIAL"
download_existing_if_present "$DEV_SUMS_NAME" "$REMOTE_DEV"
download_existing_if_present "SHA256SUMS" "$REMOTE_ALL"
download_existing_if_present "manifest.json" "$REMOTE_MANIFEST"
if ! jq -e '.artifacts | type == "array"' "$REMOTE_MANIFEST" >/dev/null 2>&1; then
  echo "error: downloaded manifest.json from ${REPO}@${TAG} is invalid" >&2
  exit 1
fi

merge_checksum_file "$REMOTE_OFFICIAL" "$OFFICIAL_UPDATES" "$STAGE_DIR/$OFFICIAL_SUMS_NAME"
merge_checksum_file "$REMOTE_ALL" "$ALL_UPDATES" "$STAGE_DIR/SHA256SUMS"
if [[ -s "$DEV_UPDATES" ]]; then
  merge_checksum_file "$REMOTE_DEV" "$DEV_UPDATES" "$STAGE_DIR/$DEV_SUMS_NAME"
fi

jq -s --arg checksums "$OFFICIAL_SUMS_NAME" '
  (.[0].artifacts // []) as $old |
  (.[1].artifacts // []) as $new |
  ($new | map(.name)) as $new_names |
  {
    checksums: $checksums,
    artifacts: (([$old[] | select(.name as $n | ($new_names | index($n)) == null)] + $new) | sort_by(.name))
  }
' "$REMOTE_MANIFEST" "$DIST_DIR/manifest.json" > "$STAGE_DIR/manifest.json"

for asset_name in "${DATA_FILES[@]}"; do
  upload_asset "$RELEASE_JSON" "$RELEASE_ID" "$STAGE_DIR/$asset_name" "$asset_name"
done

# Upload checksum files last so the in-app updater never observes a checksum before its installer exists.
upload_asset "$RELEASE_JSON" "$RELEASE_ID" "$STAGE_DIR/manifest.json" "manifest.json"
if [[ -f "$STAGE_DIR/$DEV_SUMS_NAME" ]]; then
  upload_asset "$RELEASE_JSON" "$RELEASE_ID" "$STAGE_DIR/$DEV_SUMS_NAME" "$DEV_SUMS_NAME"
fi
upload_asset "$RELEASE_JSON" "$RELEASE_ID" "$STAGE_DIR/SHA256SUMS" "SHA256SUMS"
upload_asset "$RELEASE_JSON" "$RELEASE_ID" "$STAGE_DIR/$OFFICIAL_SUMS_NAME" "$OFFICIAL_SUMS_NAME"

if [[ "$SKIP_NOTES" -eq 0 && "$IS_PRERELEASE" != "true" && "$TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  if [[ -f "changelog.json" ]] && jq -e --arg tag "$TAG" '.versions[] | select(.tag == $tag)' changelog.json >/dev/null 2>&1 && command -v dart >/dev/null 2>&1 && [[ -f ".dart_tool/package_config.json" ]]; then
    UPDATED_JSON="$TMP_DIR/release-updated.json"
    api_get "https://api.github.com/repos/${REPO}/releases/${RELEASE_ID}" > "$UPDATED_JSON"
    NAMES_DIR="$TMP_DIR/asset-names"
    mkdir -p "$NAMES_DIR"
    while IFS= read -r existing_name; do
      [[ -n "$existing_name" ]] && : > "$NAMES_DIR/$existing_name"
    done < <(jq -r '.assets[]?.name' "$UPDATED_JSON")

    BODY_FILE="$TMP_DIR/release.md"
    if dart tool/changelog.dart render fork-release --tag "$TAG" --repo "$REPO" --assets "$NAMES_DIR" --out "$BODY_FILE"; then
      PAYLOAD="$TMP_DIR/patch.json"
      jq -Rs '{body: .}' "$BODY_FILE" > "$PAYLOAD"
      echo "Updating release notes for ${TAG}..."
      curl -fsSL --retry 3 --retry-delay 2 \
        -X PATCH \
        -K "$CURL_AUTH_CFG" \
        -H "Accept: application/vnd.github+json" \
        -H "X-GitHub-Api-Version: 2022-11-28" \
        -H "Content-Type: application/json" \
        --data-binary "@${PAYLOAD}" \
        "https://api.github.com/repos/${REPO}/releases/${RELEASE_ID}" >/dev/null
    fi
  else
    echo "Skipping release notes update (changelog entry or Dart package config unavailable)."
  fi
fi

echo "Done: attached ${#DATA_FILES[@]} asset(s) to ${REPO}@${TAG}."
