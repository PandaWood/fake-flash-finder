#!/usr/bin/env bash
set -euo pipefail

# Fake Flash Finder installer
# Usage: curl -sSL https://raw.githubusercontent.com/PandaWood/fake-flash-finder/main/install.sh | bash
#
# Run this as your normal user, NOT under sudo: the script calls sudo itself
# where it needs root. On Arch this is a hard requirement, because makepkg
# refuses to run as root.

REPO="PandaWood/fake-flash-finder"
API="https://api.github.com/repos/${REPO}/releases/latest"
DOWNLOAD="https://github.com/${REPO}/releases/latest/download"

TEMP_DIR="$(mktemp -d)"
# apt reads the .deb as the unprivileged _apt user, so it must be able to
# enter this directory.
chmod 755 "$TEMP_DIR"
cleanup() {
  if [ -n "${TEMP_DIR:-}" ]; then
    rm -rf "$TEMP_DIR"
  fi
}
trap cleanup EXIT
trap 'echo ""; echo "❌ Installation cancelled."; exit 1' INT TERM

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

# Which install path to take. Everything that isn't recognised falls back to
# the "Building from source" instructions in INSTALL.
detect_family() {
  if [ ! -r /etc/os-release ]; then
    echo "unknown"
    return
  fi
  # shellcheck disable=SC1091
  . /etc/os-release
  for id in "${ID:-}" ${ID_LIKE:-}; do
    case "$id" in
      debian | ubuntu) echo "debian"; return ;;
      arch | cachyos | manjaro | endeavouros) echo "arch"; return ;;
    esac
  done
  echo "unknown"
}

install_debian() {
  echo "🔍 Fetching latest Fake Flash Finder release..."
  local url deb
  # The .deb's name includes the version, so ask the API for it.
  url="$(curl -sSL --fail "$API" \
    | grep -o '"browser_download_url": *"[^"]*\.deb"' \
    | head -1 \
    | cut -d '"' -f 4)"
  if [ -z "$url" ]; then
    echo "❌ Error: Could not find a .deb in the latest release"
    exit 1
  fi

  deb="${TEMP_DIR}/$(basename "$url")"
  echo "📥 Downloading $(basename "$url")..."
  curl -sSL --fail "$url" -o "$deb"
  chmod 644 "$deb"

  echo "📦 Installing Fake Flash Finder..."
  $SUDO apt-get update -qq
  if ! $SUDO apt-get install -y "$deb"; then
    echo ""
    echo "❌ apt could not install the package."
    echo "   It needs Debian 13 or Ubuntu 25.04 or later. Ubuntu 24.04 and"
    echo "   Linux Mint 22 are not supported: their Qt is too old."
    exit 1
  fi
}

install_arch() {
  echo "📥 Downloading PKGBUILD from the latest release..."
  curl -sSL --fail "${DOWNLOAD}/PKGBUILD" -o "${TEMP_DIR}/PKGBUILD"
  cd "$TEMP_DIR"

  # Install the dependencies and the built package with pacman ourselves
  # rather than with makepkg -si: makepkg runs `sudo -k pacman`, which ignores
  # the cached password and asks for it again at each step.
  local deps
  # shellcheck disable=SC1091,SC2154
  deps="$(source ./PKGBUILD && printf '%s\n' "${depends[@]}" "${makedepends[@]}")"

  # Only install what is missing, and never upgrade anything already
  # installed: naming an installed package to pacman -S (even with --needed)
  # upgrades it to the sync database's version, and on a system whose
  # databases are newer than its packages that is a partial upgrade, which
  # can break the desktop (e.g. Qt upgraded without the Plasma built for it).
  local missing targets upgrades=""
  # shellcheck disable=SC2086
  missing="$(pacman -T base-devel $deps || true)"
  if [ -n "$missing" ]; then
    # shellcheck disable=SC2086
    targets="$(pacman -Sp --print-format '%n' $missing)"
    for pkg in $targets; do
      if pacman -Qq "$pkg" >/dev/null 2>&1; then
        upgrades="$upgrades $pkg"
      fi
    done
    if [ -n "$upgrades" ]; then
      echo "❌ Installing the dependencies would upgrade packages you already"
      echo "   have:$upgrades"
      echo "   Upgrading only some packages can break your system. Run a full"
      echo "   update first (sudo pacman -Syu), reboot, then run this again."
      exit 1
    fi
    echo "📦 Installing missing dependencies:" $missing
    # shellcheck disable=SC2086
    $SUDO pacman -S --noconfirm $missing
  fi

  echo "🔨 Building Fake Flash Finder..."
  makepkg -f --noconfirm

  echo "📦 Installing Fake Flash Finder..."
  $SUDO pacman -U --noconfirm ./*.pkg.tar.zst
}

FAMILY="$(detect_family)"

case "$FAMILY" in
  debian)
    ;;
  arch)
    if [ -z "$SUDO" ]; then
      echo "❌ Do not run this installer as root on Arch: makepkg refuses to"
      echo "   run as root. Re-run it as your normal user:"
      echo ""
      echo "   curl -sSL https://raw.githubusercontent.com/${REPO}/main/install.sh | bash"
      exit 1
    fi
    ;;
  *)
    echo "ℹ️  No package is available for this distro yet."
    echo ""
    echo "   See \"Building from source\" in"
    echo "   https://github.com/${REPO}/blob/main/INSTALL"
    exit 0
    ;;
esac

# Prime the sudo credential cache up front. sudo reads its prompt from the
# terminal, so this works even though stdin is the piped script; but pacman
# and apt prompts would read EOF, hence --noconfirm / -y throughout.
if [ -n "$SUDO" ]; then
  if ! $SUDO -v; then
    echo "❌ Error: this installer needs sudo access."
    exit 1
  fi
fi

"install_${FAMILY}"

echo ""
echo "✓ Fake Flash Finder installed successfully!"
echo ""
echo "Open it from your app menu, or run: fake-flash-finder"
