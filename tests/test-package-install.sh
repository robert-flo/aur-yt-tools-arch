#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PKGBUILD_PATH="$PACKAGE_DIR/PKGBUILD"

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$1"; }

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

[[ -f "$PKGBUILD_PATH" ]] || fail "falta PKGBUILD"

for dep in bash yt-dlp ffmpeg aria2 deno python python-curl_cffi python-mutagen python-secretstorage; do
  grep -Eq "['\"]${dep}['\"]" "$PKGBUILD_PATH" \
    || fail "PKGBUILD no declara dependencia $dep"
done
pass "todas las 9 dependencias duras declaradas"

grep -q 'PREFIX=/usr/local' "$PKGBUILD_PATH" || fail "package() no usa PREFIX=/usr/local"
pass "package() usa PREFIX=/usr/local"

[[ -f "$PACKAGE_DIR/.SRCINFO" ]] || fail "falta .SRCINFO"
pass ".SRCINFO presente"

if command -v makepkg >/dev/null 2>&1; then
  cp -a "$PACKAGE_DIR/." "$tmp_dir/build"
  (
    cd "$tmp_dir/build"
    rm -rf src pkg ./*.pkg.tar.*
    makepkg --nodeps --noconfirm >/dev/null
  )
  shopt -s nullglob
  pkgs=("$tmp_dir/build"/aur-yt-tools-*.pkg.tar.*)
  shopt -u nullglob
  [[ ${#pkgs[@]} -ge 1 ]] || fail "makepkg no produjo aur-yt-tools-*.pkg.tar.*"
  tar_listing="$tmp_dir/tar.list"
  pkg_root="$tmp_dir/root"
  mkdir -p "$pkg_root"
  bsdtar -tvf "${pkgs[0]}" >"$tar_listing"
  bsdtar -xf "${pkgs[0]}" -C "$pkg_root"
  for b in yt-audio yt-audio-playlist yt-video yt-video-playlist yt-x yt-dlp-music-postprocess; do
    grep -q "usr/local/bin/$b" "$tar_listing" || fail "el paquete no contiene usr/local/bin/$b"
    test -x "$pkg_root/usr/local/bin/$b" || fail "usr/local/bin/$b no es ejecutable"
  done
  grep -q 'usr/local/lib/yt-tools/yt-common.sh' "$tar_listing" || fail "falta usr/local/lib/yt-tools/yt-common.sh"
  grep -q 'zt/yt-downloads' "$tar_listing" && fail "el paquete no debe crear /zt/yt-downloads"
  pass "paquete instala los 6 ejecutables en /usr/local/bin/ y yt-common.sh en /usr/local/lib/yt-tools/"
  diff -u "$PACKAGE_DIR/.SRCINFO" <(cd "$PACKAGE_DIR" && makepkg --printsrcinfo) ||
    fail ".SRCINFO está desincronizado respecto a PKGBUILD"
  pass ".SRCINFO sincronizado con PKGBUILD"
else
  echo "SKIP: makepkg no está en este host; CI archlinux:latest cubre el empaquetado"
fi
