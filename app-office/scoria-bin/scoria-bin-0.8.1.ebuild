# Copyright 2026 salad
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg-utils

DESCRIPTION="Native knowledge base and Obsidian-compatible Markdown editor (prebuilt binary)"
HOMEPAGE="https://scoria.cc/ https://github.com/RAGTUX-COM/Scoria"
SRC_URI="https://github.com/RAGTUX-COM/Scoria/releases/download/v${PV}/scoria-v${PV}-x86_64-unknown-linux-gnu.tar.gz -> ${P}-linux-x86_64.tar.gz"

S="${WORKDIR}/scoria-v${PV}-x86_64-unknown-linux-gnu"

LICENSE="MIT"
SLOT="0"
KEYWORDS="-* amd64"

RDEPEND="
	>=sys-libs/glibc-2.43
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/libglvnd
	media-libs/vulkan-loader
	x11-libs/libxcb[xkb]
	x11-libs/libxkbcommon[X]
	x11-misc/xdg-utils
"
IDEPEND="
	dev-util/desktop-file-utils
	dev-util/gtk-update-icon-cache
"
RESTRICT="strip"
QA_PREBUILT="*"

src_install() {
	# The binary links libxkbcommon, libxcb and ALSA directly, and dlopens
	# Wayland, EGL/Vulkan and the desktop portal. It launches xdg-open for
	# file and folder links.
	dobin scoria

	insinto /usr/share/applications
	doins scoria.desktop

	insinto /usr/share/icons
	doins -r icons/hicolor

	dodoc LICENSE README.md
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
