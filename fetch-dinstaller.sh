#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
manifest="$script_dir/dinstaller-release.env"
dest="$script_dir/airootfs/usr/local/bin/dinstaller"

variant=""
version=""
sha256=""
verify=1

usage() {
  cat <<'EOF'
Usage: ./fetch-dinstaller.sh [options]

Download the pinned dinstaller AppImage into airootfs/usr/local/bin/dinstaller.

Options:
  --variant regular|immutable  AppImage variant to fetch (default: immutable
                               on the immutable branch, otherwise regular)
  --version TAG                Override DINSTALLER_VERSION from
                               dinstaller-release.env
  --sha256 HASH                Override the pinned SHA-256 checksum
  --no-verify                  Skip SHA-256 verification (not recommended)
  -h, --help                   Show this help
EOF
}

while (($#)); do
  case "$1" in
    --variant)
      variant="${2:?--variant requires a value}"
      shift 2
      ;;
    --version)
      version="${2:?--version requires a value}"
      shift 2
      ;;
    --sha256)
      sha256="${2:?--sha256 requires a value}"
      shift 2
      ;;
    --no-verify)
      verify=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -f "$manifest" ]]; then
  # shellcheck disable=SC1090
  source "$manifest"
fi

version="${version:-${DINSTALLER_VERSION:-}}"

if [[ -z "$variant" ]]; then
  if [[ -n "${DINSTALLER_VARIANT:-}" ]]; then
    variant="$DINSTALLER_VARIANT"
  elif branch="$(git -C "$script_dir" symbolic-ref --short -q HEAD 2>/dev/null)" && [[ "$branch" == "immutable" ]]; then
    variant="immutable"
  else
    variant="regular"
  fi
fi

case "$variant" in
  regular)
    asset="DistroInstaller-x86_64.AppImage"
    default_sha="${DINSTALLER_SHA256_REGULAR:-}"
    ;;
  immutable)
    asset="DistroInstaller-immutable-x86_64.AppImage"
    default_sha="${DINSTALLER_SHA256_IMMUTABLE:-}"
    ;;
  *)
    echo "Unsupported variant: $variant (expected 'regular' or 'immutable')" >&2
    exit 2
    ;;
esac

if [[ -z "$version" ]]; then
  echo "DINSTALLER_VERSION is not set in $manifest and --version was not provided." >&2
  exit 1
fi

sha256="${sha256:-${default_sha:-}}"

if ((verify)) && [[ -z "$sha256" ]]; then
  echo "No SHA-256 checksum is pinned for $variant ($version). Pass --sha256 or --no-verify." >&2
  exit 1
fi

url="${DINSTALLER_DOWNLOAD_BASE:-https://github.com/ochibani/dinstaller/releases/download}/${version}/${asset}"

file_sha256() {
  sha256sum "$1" | awk '{print $1}'
}

if [[ -f "$dest" ]] && ((verify)) && [[ "$(file_sha256 "$dest")" == "$sha256" ]]; then
  echo "dinstaller $version ($variant) is already installed at $dest"
  exit 0
fi

tmp="$(mktemp "${TMPDIR:-/tmp}/dinstaller.XXXXXX.AppImage")"
trap 'rm -f "$tmp"' EXIT

echo "Downloading $asset ($version)..."
curl -fL --retry 3 --retry-delay 5 -o "$tmp" "$url"

if ((verify)); then
  actual="$(file_sha256 "$tmp")"
  if [[ "$actual" != "$sha256" ]]; then
    echo "SHA-256 mismatch for $asset" >&2
    echo "Expected: $sha256" >&2
    echo "Actual:   $actual" >&2
    exit 1
  fi
  echo "SHA-256 verified."
else
  echo "Skipping SHA-256 verification."
fi

install -d "$(dirname -- "$dest")"
install -m 0755 "$tmp" "$dest"
echo "Installed $asset -> $dest"
