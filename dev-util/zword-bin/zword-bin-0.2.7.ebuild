# Copyright 2026 salad
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	ab_glyph@0.2.33
	ab_glyph_rasterizer@0.1.10
	accesskit@0.25.2
	accesskit_atspi_common@0.21.2
	accesskit_consumer@0.39.3
	accesskit_ios@0.3.0
	accesskit_macos@0.27.3
	accesskit_unix@0.24.2
	accesskit_windows@0.35.3
	accesskit_winit@0.34.3
	adler2@2.0.1
	ahash@0.8.17
	android-activity@0.6.1
	android-properties@0.2.2
	arboard@3.7.0
	arrayref@0.3.9
	arrayvec@0.7.9
	as-raw-xcb-connection@1.0.1
	async-broadcast@0.7.2
	async-channel@2.5.0
	async-executor@1.14.1
	async-io@2.6.0
	async-lock@3.5.0
	async-process@2.6.0
	async-recursion@1.2.0
	async-signal@0.2.15
	async-task@4.8.0
	async-trait@0.1.92
	atomic-waker@1.1.2
	atspi-common@0.13.0
	atspi-proxies@0.13.0
	atspi@0.29.0
	autocfg@1.5.1
	base64@0.23.1
	bit-set@0.10.0
	bit-vec@0.9.1
	bitflags@1.3.2
	bitflags@2.13.2
	block-buffer@0.10.4
	block2@0.5.1
	block2@0.6.2
	blocking@1.7.0
	bumpalo@3.20.4
	bytemuck@1.25.2
	bytemuck_derive@1.12.1
	byteorder-lite@0.1.0
	bytes@1.12.2
	calloop-wayland-source@0.3.0
	calloop-wayland-source@0.4.1
	calloop@0.13.0
	calloop@0.14.5
	cc@1.13.0
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	cgl@0.3.2
	clipboard-win@5.5.0
	codespan-reporting@0.13.1
	color@0.3.3
	combine@4.6.10
	concurrent-queue@2.5.0
	core-foundation-sys@0.8.7
	core-foundation@0.9.4
	core-graphics-types@0.1.3
	core-graphics@0.23.2
	cpp_demangle@0.6.0
	cpufeatures@0.2.17
	crc32fast@1.5.6
	crossbeam-channel@0.5.17
	crossbeam-utils@0.8.23
	crunchy@0.2.4
	crypto-common@0.1.7
	cursor-icon@1.2.0
	digest@0.10.7
	dispatch2@0.3.1
	dispatch@0.2.0
	dlib@0.5.3
	document-features@0.2.12
	downcast-rs@1.2.1
	dpi@0.1.2
	ecolor@0.38.0
	eframe@0.38.0
	egui-wgpu@0.38.0
	egui-winit@0.38.0
	egui@0.38.0
	egui_extras@0.38.0
	egui_glow@0.38.0
	egui_system_font_provider@0.38.0
	either@1.19.0
	emath@0.38.0
	endi@1.1.1
	enum-map-derive@1.0.1
	enum-map@3.1.0
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	enumn@0.1.14
	epaint@0.38.0
	epaint_default_fonts@0.38.0
	equivalent@1.0.3
	errno@0.3.15
	error-code@3.4.0
	euclid@0.22.14
	event-listener-strategy@0.5.4
	event-listener@5.4.2
	fastrand@2.5.0
	fax@0.2.7
	fdeflate@0.3.7
	fearless_simd@1.3.0
	fearless_simd_macros@0.1.0
	find-msvc-tools@0.1.17
	fixedbitset@0.5.9
	flate2@1.1.11
	foldhash@0.1.5
	foldhash@0.2.0
	font-types@0.12.7
	fontique@0.13.0
	foreign-types-macros@0.2.4
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	futures-core@0.3.34
	futures-io@0.3.34
	futures-lite@2.7.0
	futures-macro@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	generic-array@0.14.7
	gethostname@1.1.0
	getrandom@0.4.4
	gl_generator@0.14.0
	glifo@0.5.0
	glow@0.17.0
	glutin-winit@0.5.0
	glutin@0.32.3
	glutin_egl_sys@0.7.1
	glutin_glx_sys@0.6.1
	glutin_wgl_sys@0.6.1
	guillotiere@0.7.0
	half@2.7.1
	harfrust@0.15.0
	hashbrown@0.15.5
	hashbrown@0.17.2
	hermit-abi@0.5.3
	hex@0.4.3
	image@0.25.10
	indexmap@2.14.2
	itertools@0.15.0
	itoa@1.0.19
	jni-macros@0.22.4
	jni-sys-macros@0.4.1
	jni-sys@0.3.1
	jni-sys@0.4.1
	jni@0.22.4
	jobserver@0.1.35
	js-sys@0.3.107
	keyboard-types@0.8.3
	khronos_api@3.1.0
	kurbo@0.13.1
	libc@0.2.191
	libloading@0.8.9
	libm@0.2.16
	libredox@0.1.25
	linebender_resource_handle@0.1.1
	linux-raw-sys@0.12.1
	linux-raw-sys@0.4.15
	litrs@1.1.0
	lock_api@0.4.14
	log@0.4.35
	memchr@2.8.4
	memmap2@0.9.12
	memoffset@0.9.1
	mime@0.3.18
	mime_guess2@2.3.1
	miniz_oxide@0.8.9
	miniz_oxide@0.9.1
	moxcms@0.8.1
	muda@0.22.2
	naga-types@30.0.2
	naga@30.0.2
	ndk-context@0.1.1
	ndk-sys@0.6.0+11769913
	ndk@0.9.0
	nohash-hasher@0.2.0
	nom@8.0.0
	num-traits@0.2.19
	num_enum@0.7.6
	num_enum_derive@0.7.6
	objc-sys@0.3.5
	objc2-app-kit@0.2.2
	objc2-app-kit@0.3.2
	objc2-cloud-kit@0.2.2
	objc2-contacts@0.2.2
	objc2-core-data@0.2.2
	objc2-core-foundation@0.3.2
	objc2-core-graphics@0.3.2
	objc2-core-image@0.2.2
	objc2-core-location@0.2.2
	objc2-core-text@0.3.2
	objc2-encode@4.1.0
	objc2-foundation@0.2.2
	objc2-foundation@0.3.2
	objc2-io-surface@0.3.2
	objc2-link-presentation@0.2.2
	objc2-metal@0.2.2
	objc2-quartz-core@0.2.2
	objc2-symbols@0.2.2
	objc2-ui-kit@0.2.2
	objc2-ui-kit@0.3.2
	objc2-uniform-type-identifiers@0.2.2
	objc2-uniform-type-identifiers@0.3.2
	objc2-user-notifications@0.2.2
	objc2@0.5.3
	objc2@0.6.5
	once_cell@1.21.4
	orbclient@0.3.55
	ordered-stream@0.2.0
	os_pipe@1.2.4
	owned_ttf_parser@0.25.3
	parking@2.2.1
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	parlance@0.1.2
	peniko@0.6.1
	percent-encoding@2.3.2
	petgraph@0.8.3
	phf@0.11.3
	phf@0.14.0
	phf_generator@0.11.3
	phf_generator@0.14.0
	phf_macros@0.11.3
	phf_macros@0.14.0
	phf_shared@0.11.3
	phf_shared@0.14.0
	pin-project-internal@1.2.0
	pin-project-lite@0.2.19
	pin-project@1.2.0
	piper@0.2.5
	pkg-config@0.3.34
	plain@0.2.3
	png@0.18.1
	poll-promise@0.3.0
	polling@3.12.0
	pollster@1.0.3
	polycool@0.4.0
	portable-atomic-util@0.2.8
	portable-atomic@1.15.0
	proc-macro-crate@3.5.0
	proc-macro2@1.0.107
	profiling@1.0.18
	pxfm@0.1.30
	quick-error@2.0.1
	quick-xml@0.41.0
	quote@1.0.47
	r-efi@7.2.0
	rand@0.8.8
	rand_core@0.6.4
	raw-window-handle@0.6.2
	read-fonts@0.46.0
	redox_syscall@0.4.1
	redox_syscall@0.5.18
	redox_syscall@0.9.5
	regex-lite@0.1.9
	renderdoc-sys@1.1.0
	rfd@0.18.0
	ron@0.12.3
	roxmltree@0.21.3
	rustc-demangle@0.1.28
	rustc-hash@1.1.0
	rustc-hash@2.1.4
	rustc_version@0.4.1
	rustix@0.38.44
	rustix@1.1.6
	rustversion@1.0.23
	same-file@1.0.6
	scoped-tls@1.0.1
	scopeguard@1.2.0
	sctk-adwaita@0.10.1
	self_cell@1.3.0
	semver@1.0.28
	send_wrapper@0.6.0
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_json@1.0.157
	serde_repr@0.1.21
	sha2@0.10.9
	shlex@2.0.1
	signal-hook-registry@1.4.9
	simd-adler32@0.3.10
	simd_cesu8@1.2.1
	simdutf8@0.1.5
	siphasher@1.0.5
	skrifa@0.49.0
	slab@0.4.12
	slotmap@1.1.1
	smallvec@1.16.6
	smithay-client-toolkit@0.19.2
	smithay-client-toolkit@0.20.0
	smithay-clipboard@0.7.3
	smol_str@0.2.2
	socket2@0.6.5
	stable_deref_trait@1.2.1
	static_assertions@1.1.0
	strict-num@0.1.1
	syn@2.0.119
	syn@3.0.10
	synstructure@0.14.0
	sys-locale@0.3.2
	tempfile@3.27.0
	thiserror-impl@1.0.69
	thiserror-impl@2.0.21
	thiserror@1.0.69
	thiserror@2.0.21
	tiff@0.11.3
	tiny-skia-path@0.11.4
	tiny-skia@0.11.4
	tokio@1.54.1
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.25.21+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing@0.1.44
	tree_magic_mini@3.2.2
	ttf-parser@0.25.1
	type-map@0.5.1
	typeid@1.0.3
	typenum@1.20.1
	uds_windows@1.2.1
	unicase@2.10.0
	unicode-general-category@1.1.0
	unicode-ident@1.0.27
	unicode-properties@0.1.5
	unicode-script@0.5.9
	unicode-segmentation@1.14.0
	unicode-width@0.2.3
	uuid@1.29.3
	vello_common@0.4.0
	vello_cpu@0.4.0
	version_check@0.9.5
	walkdir@2.5.1
	wasm-bindgen-futures@0.4.80
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	wayland-backend@0.3.17
	wayland-client@0.31.15
	wayland-csd-frame@0.3.0
	wayland-cursor@0.31.14
	wayland-protocols-experimental@20250721.0.1
	wayland-protocols-misc@0.3.12
	wayland-protocols-plasma@0.3.12
	wayland-protocols-wlr@0.3.12
	wayland-protocols@0.32.13
	wayland-scanner@0.31.11
	wayland-sys@0.31.11
	web-sys@0.3.107
	web-time@1.1.0
	weezl@0.1.12
	wgpu-core-deps-windows-linux-android@30.0.2
	wgpu-core@30.0.2
	wgpu-hal@30.0.2
	wgpu-naga-bridge@30.0.2
	wgpu-types@30.0.2
	wgpu@30.0.2
	winapi-util@0.1.11
	windows-collections@0.3.2
	windows-core@0.62.2
	windows-future@0.3.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.101.0
	windows-link@0.2.1
	windows-numerics@0.3.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.101.0
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-sys@0.61.2
	windows-targets@0.52.6
	windows-threading@0.2.1
	windows@0.62.2
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	winit@0.30.13
	winnow@1.0.5
	wl-clipboard-rs@0.9.5
	x11-dl@2.21.0
	x11rb-protocol@0.13.2
	x11rb@0.13.2
	xcursor@0.3.12
	xkbcommon-dl@0.4.2
	xkeysym@0.2.1
	xml-rs@0.8.29
	yeslogic-fontconfig-sys@6.0.2
	yoke-derive@0.8.4
	yoke@0.8.4
	zbus-lockstep-macros@0.5.2
	zbus-lockstep@0.5.2
	zbus@5.19.1
	zbus_macros@5.19.1
	zbus_names@4.3.5
	zbus_xml@5.2.1
	zcheapstr@1.4.0
	zerocopy-derive@0.8.66
	zerocopy@0.8.66
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zlib-rs@0.6.9
	zmij@1.0.23
	zune-core@0.5.4
	zune-jpeg@0.5.15
	zvariant@5.15.1
	zvariant_derive@5.15.1
	zvariant_utils@4.2.0
"

# The GUI is optional and built from source with the matching engine version;
# keep the Rust toolchain and crate list conditional on the gui USE flag.
CARGO_OPTIONAL=1
RUST_MIN_VER="1.98"

inherit cargo xdg-utils

DESCRIPTION="Fast reverse-engineering engine and decompiler with CLI, MCP server, and optional desktop GUI (prebuilt engine)"
HOMEPAGE="https://github.com/sai2fast/zword"
SRC_URI="
	https://github.com/sai2fast/zword/releases/download/v${PV}/zword-v${PV}-x86_64-unknown-linux-gnu.tar.gz -> ${P}-linux-x86_64.tar.gz
	gui? (
		https://github.com/sai2fast/zword/archive/refs/tags/v${PV}.tar.gz -> ${P}-src.tar.gz
		${CARGO_CRATE_URIS}
	)
"

S="${WORKDIR}"

LICENSE="Apache-2.0"
# Dependent crate licenses
LICENSE+=" 0BSD Apache-2.0-with-LLVM-exceptions BSD BSD-2 GPL-2 ISC MIT OFL-1.1 UbuntuFontLicense-1.0 Unicode-3.0 Unlicense ZLIB"
SLOT="0"
KEYWORDS="-* amd64"
IUSE="gui"

RDEPEND="
	>=sys-libs/glibc-2.34
	gui? (
		dev-libs/wayland
		media-libs/fontconfig
		media-libs/libglvnd
		sys-apps/dbus
		sys-apps/xdg-desktop-portal
		x11-libs/libX11
		x11-libs/libXcursor
		x11-libs/libXi
		x11-libs/libXrandr
		x11-libs/libxcb
		x11-libs/libxkbcommon[X]
	)
"
IDEPEND="
	gui? (
		dev-util/desktop-file-utils
		dev-util/gtk-update-icon-cache
	)
"
BDEPEND="
	gui? ( ${RUST_DEPEND} )
"

QA_PREBUILT="usr/bin/zword usr/bin/zword-mcp"
QA_FLAGS_IGNORED="usr/bin/zword-gui"

pkg_setup() {
	if use gui; then
		rust_pkg_setup
	fi
}

src_unpack() {
	local archive
	for archive in ${A}; do
		case ${archive} in
			*.crate) ;;
			*) unpack "${archive}" ;;
		esac
	done

	if use gui; then
		cargo_crate_unpack
		cargo_gen_config
	fi
}

src_configure() {
	if use gui; then
		local source_dir="${WORKDIR}/zword-${PV}"
		cargo_src_configure \
			--locked \
			--manifest-path "${source_dir}/gui/Cargo.toml" \
			--target-dir "${source_dir}/gui/target"
	fi
}

src_compile() {
	if use gui; then
		cargo_src_compile
	fi
}

src_install() {
	local engine_dir="${WORKDIR}/zword-v${PV}-x86_64-unknown-linux-gnu"

	# Prebuilt engine: CLI and MCP server. Both link glibc, libm and libgcc_s.
	dobin "${engine_dir}/zword" "${engine_dir}/zword-mcp"

	# Keep the upstream prebuilt binaries byte-identical; only strip the GUI
	# compiled from source.
	dostrip -x /usr/bin/zword /usr/bin/zword-mcp

	dodoc \
		"${engine_dir}/README.md" \
		"${engine_dir}/CHANGELOG.md" \
		"${engine_dir}/SECURITY.md" \
		"${engine_dir}/LICENSE" \
		"${engine_dir}/THIRD-PARTY-NOTICES.txt"

	insinto "/usr/share/doc/${PF}"
	doins -r \
		"${engine_dir}/docs" \
		"${engine_dir}/examples" \
		"${engine_dir}/skills"

	if use gui; then
		local source_dir="${WORKDIR}/zword-${PV}"

		# The GUI dlopens Wayland, X11, xkbcommon, EGL/GL and D-Bus, and
		# uses the desktop portal for file dialogs (no direct GTK link).
		dobin "${source_dir}/gui/target/$(usex debug debug release)/zword-gui"

		insinto /usr/share/applications
		doins "${FILESDIR}/zword-gui.desktop"

		insinto /usr/share/icons
		doins -r "${FILESDIR}/hicolor"

		docinto gui
		dodoc \
			"${source_dir}/gui/README.md" \
			"${source_dir}/gui/DEVELOPMENT.md" \
			"${source_dir}/gui/NOTICES.md"
		insinto "/usr/share/doc/${PF}/gui"
		doins -r "${source_dir}/gui/licenses" "${source_dir}/gui/assets/fonts"
	fi
}

pkg_postinst() {
	if use gui; then
		xdg_desktop_database_update
		xdg_icon_cache_update
	fi
}

pkg_postrm() {
	if use gui; then
		xdg_desktop_database_update
		xdg_icon_cache_update
	fi
}
