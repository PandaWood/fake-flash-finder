#!/bin/bash
# Build an installable package from this working tree.
#
#   ./build.sh deb    on Debian/Ubuntu: build/fake-flash-finder_<version>-1_<arch>.deb
#   ./build.sh arch   on Arch/CachyOS:  build/arch/fake-flash-finder-<version>-1-<arch>.pkg.tar.zst
set -euo pipefail

cd "$(dirname "$0")"
NAME=fake-flash-finder
VERSION="$(sed -n 's/^project([^ ]* VERSION \([0-9.]*\).*/\1/p' CMakeLists.txt)"

case "${1:-}" in
deb)
    rm -rf build/deb
    cmake -B build/deb -DCMAKE_BUILD_TYPE=Release
    cmake --build build/deb --parallel
    ctest --test-dir build/deb --output-on-failure
    (cd build/deb && cpack -G DEB)
    DEB="$(ls build/deb/${NAME}_${VERSION}-*.deb)"
    mv "$DEB" build/
    echo ""
    echo "Built:   build/$(basename "$DEB")"
    echo "Install: sudo apt install ./build/$(basename "$DEB")"
    ;;
arch)
    # makepkg uses a source tarball that is already there instead of
    # downloading the release, so pack this working tree under the name the
    # PKGBUILD expects.
    rm -rf build/arch
    mkdir -p build/arch
    cp packaging/arch/PKGBUILD build/arch/
    git ls-files -co --exclude-standard -z \
        | tar --null -T - --transform "s,^,${NAME}-${VERSION}/," \
              -czf "build/arch/${NAME}-${VERSION}.tar.gz"
    (cd build/arch && makepkg -sf)
    PKG="$(ls build/arch/${NAME}-${VERSION}-*.pkg.tar.zst)"
    echo ""
    echo "Built:   $PKG"
    echo "Install: sudo pacman -U $PKG"
    ;;
*)
    echo "Usage: $0 deb|arch" >&2
    exit 1
    ;;
esac
