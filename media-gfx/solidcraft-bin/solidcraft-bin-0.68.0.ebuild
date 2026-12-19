# Copyright 2026 salad
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg-utils

DESCRIPTION="Open-source parametric 3D CAD (prebuilt binary)"
HOMEPAGE="https://solidcraft.io/ https://github.com/tangency-labs/solidcraft"
SRC_URI="https://github.com/tangency-labs/solidcraft/releases/download/v${PV}/solidcraft-${PV}-linux-x86_64.tar.gz -> ${P}-linux-x86_64.tar.gz"

S="${WORKDIR}/solidcraft-${PV}-linux-x86_64"

LICENSE="|| ( MIT Apache-2.0 )"
SLOT="0"
KEYWORDS="-* amd64"

RDEPEND="
	>=sys-libs/glibc-2.35
	dev-libs/wayland
	media-libs/libglvnd
	media-libs/vulkan-loader
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
	x11-misc/xdg-utils
"
RESTRICT="strip"
QA_PREBUILT="*"

src_install() {
	# The app links glibc and libgcc_s, and dlopens X11/Wayland, xkbcommon,
	# Vulkan/EGL and D-Bus. Its crash symbol index is looked up under
	# /usr/lib/solidcraft by the binary itself.
	exeinto /usr/lib/solidcraft
	doexe bin/solidcraft
	insinto /usr/lib/solidcraft
	doins lib/solidcraft/SolidCraft.sym.gz

	# This launcher runs the app above with --cli; it expects solidcraft beside
	# it, which is the wrapper installed next.
	dobin bin/solidcraft-cli
	newbin "${FILESDIR}"/solidcraft-wrapper solidcraft

	insinto /usr/share
	doins -r share/applications share/icons share/metainfo share/mime

	dodoc share/doc/solidcraft/LICENSE-APACHE \
		share/doc/solidcraft/LICENSE-MIT \
		share/doc/solidcraft/NOTICE \
		share/doc/solidcraft/README.md \
		share/doc/solidcraft/THIRD-PARTY-LICENSES.txt
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
	xdg_icon_cache_update
}
