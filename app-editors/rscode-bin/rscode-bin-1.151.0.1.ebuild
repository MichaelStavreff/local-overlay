# Copyright 2026 salad
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit unpacker xdg-utils

DESCRIPTION="Rust and GPUI port of Visual Studio Code (prebuilt binary)"
HOMEPAGE="https://github.com/rokartur/rscode"
SRC_URI="https://github.com/rokartur/rscode/releases/download/v${PV}/RSCode-${PV}-linux-x64.deb -> ${P}-linux-x64.deb"

S="${WORKDIR}"

LICENSE="Apache-2.0 MIT"
SLOT="0"
KEYWORDS="-* amd64"

RDEPEND="
	!app-editors/rscode
	>=sys-libs/glibc-2.39
	app-misc/ca-certificates
	dev-db/sqlite:3
	dev-libs/glib:2
	dev-libs/openssl:0/3
	media-libs/vulkan-loader
	net-libs/webkit-gtk:4.1
	net-misc/curl
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-misc/xdg-utils
"
IDEPEND="
	dev-util/desktop-file-utils
	dev-util/gtk-update-icon-cache
	x11-misc/shared-mime-info
"
RESTRICT="strip"
QA_PREBUILT="*"

src_unpack() {
	unpack_deb "${DISTDIR}/${P}-linux-x64.deb"
}

src_prepare() {
	default

	# Updates are managed by Portage, not the app's update feed.
	sed -i '/"updateUrl"/d' \
		"${S}/usr/share/rscode/resources/app/product.json" || die
}

src_install() {
	# Main payload: native rscode binary, bundled Bun, launcher, and app resources.
	dodir /usr/share
	cp -a "${S}/usr/share/rscode" "${ED}/usr/share/" || die

	# Archive-layout duplicates that are not needed under /usr/share/rscode.
	rm -f "${ED}/usr/share/rscode/com.rokartur.rscode.desktop" \
		"${ED}/usr/share/rscode/rscode.png" || die

	fperms 0755 /usr/share/rscode/rscode /usr/share/rscode/bun \
		/usr/share/rscode/bin/rscode
	dosym -r "/usr/share/rscode/bin/rscode" usr/bin/rscode

	insinto /usr/share/applications
	doins "${S}/usr/share/applications/com.rokartur.rscode.desktop" \
		"${S}/usr/share/applications/com.rokartur.rscode.UrlHandler.desktop"

	insinto /usr/share/metainfo
	newins "${S}/usr/share/appdata/com.rokartur.rscode.appdata.xml" \
		com.rokartur.rscode.metainfo.xml

	insinto /usr/share/mime/packages
	doins "${S}/usr/share/mime/packages/rscode-workspace.xml"

	insinto /usr/share/icons/hicolor/512x512/apps
	newins "${S}/usr/share/pixmaps/rscode.png" rscode.png

	insinto /usr/share/bash-completion/completions
	newins "${S}/usr/share/bash-completion/completions/rscode" rscode

	insinto /usr/share/zsh/vendor-completions
	doins "${S}/usr/share/zsh/vendor-completions/_rscode"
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
