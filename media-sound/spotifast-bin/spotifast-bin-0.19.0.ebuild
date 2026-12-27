# Copyright 2026 salad
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg-utils

DESCRIPTION="Native Spotify client (prebuilt binary)"
HOMEPAGE="https://spotifast.rocks/ https://github.com/crmne/spotifast"
SRC_URI="https://github.com/crmne/spotifast/releases/download/v${PV}/spotifast-v${PV}-x86_64-unknown-linux-gnu.tar.gz -> ${P}-linux-x86_64.tar.gz"

S="${WORKDIR}/spotifast-v${PV}-x86_64-unknown-linux-gnu"

LICENSE="MIT"
SLOT="0"
KEYWORDS="-* amd64"

RDEPEND="
	>=sys-libs/glibc-2.39
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/libglvnd
	media-video/pipewire
	sys-apps/dbus
	sys-devel/gcc:*
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libXrandr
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
	# The binary links glibc, libstdc++/libgcc_s, libpipewire and ALSA, and
	# dlopens D-Bus, EGL/GL, Wayland and X11 libraries at startup. It opens
	# links and folders through xdg-utils.
	#
	# Do not install spotifast-portable.txt beside the binary: that marker
	# lets Spotifast's built-in updater replace its own executable, which is
	# managed by Portage here.
	dobin spotifast

	insinto /usr/share/applications
	doins packaging/applications/spotifast.desktop

	insinto /usr/share/icons/hicolor/scalable/apps
	doins packaging/icons/spotifast.svg

	# Optional Omarchy theme hook and palette template.
	insinto /usr/share/spotifast/omarchy
	doins contrib/omarchy/spotifast.json.tpl
	exeinto /usr/share/spotifast/omarchy
	doexe contrib/omarchy/spotifast-theme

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
