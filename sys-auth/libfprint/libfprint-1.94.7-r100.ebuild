# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# Patched libfprint (fork of upstream 1.94.6) with the experimental
# goodixtls55x4 driver for Goodix 27c6:55a4 / 27c6:55b4 sensors.
# Upstream: https://github.com/GuNanOvO/goodix-55x4-linux

EAPI=8

inherit meson

MY_COMMIT="aaa9393d9e6b8d0f29f64879cf6c926a976bb1be"

DESCRIPTION="Library to add support for consumer fingerprint readers (Goodix 55x4 patched build)"
HOMEPAGE="
	https://fprint.freedesktop.org/
	https://github.com/GuNanOvO/goodix-55x4-linux
"
SRC_URI="https://github.com/GuNanOvO/goodix-55x4-linux/archive/${MY_COMMIT}.tar.gz -> ${P}-goodix55x4.tar.gz"

PATCHES=(
	"${FILESDIR}/goodix55x4-reset-on-cancel.patch"
)

LICENSE="LGPL-2.1+"
SLOT="2"
KEYWORDS="amd64 ~amd64"
IUSE="introspection"

RDEPEND="
	dev-libs/glib:2
	dev-libs/libgudev
	dev-libs/libgusb
	dev-libs/nss
	dev-libs/openssl:=
	media-libs/opencv
	x11-libs/pixman
	introspection? ( dev-libs/gobject-introspection )
"

DEPEND="
	${RDEPEND}
	media-libs/opencv[features2d]
"

BDEPEND="
	dev-util/glib-utils
	sys-devel/gettext
	virtual/pkgconfig
"

RESTRICT="test"

S="${WORKDIR}/goodix-55x4-linux-${MY_COMMIT}/libfprint"

src_configure() {
	local emesonargs=(
		-Ddrivers=goodixtls55x4
		$(meson_use introspection)
		-Ddoc=false
		-Dgtk-examples=false
		-Dinstalled-tests=false
		-Dudev_rules=disabled
	)

	meson_src_configure
}

src_install() {
	meson_src_install

	# The fork's installed public header fp-image.h does
	# `#include "sigfm/sigfm.hpp"` (its public API exposes SigfmImgInfo), but
	# the build system only compiles the sigfm implementation and never
	# installs the header.  Without it, any external consumer of
	# <libfprint-2/fprint.h> -- including sys-auth/fprintd -- fails to
	# compile.  Install it alongside the other public headers.
	insinto /usr/include/${PN}-${SLOT}/sigfm
	doins libfprint/sigfm/sigfm.hpp
}
