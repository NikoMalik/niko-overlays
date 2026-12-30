# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	allocator-api2@0.2.22
	bitflags@2.13.3
	cfg-if@1.0.5
	io-uring@0.7.17
	itoa@1.0.19
	libc@0.2.192
	pin-project-lite@0.2.19
	probemap@0.1.18
	tracing@0.1.45
	tracing-core@0.1.37
	uringo@0.1.0
"
RUST_MIN_VER="1.91.0"
inherit cargo

DESCRIPTION="ls but with io_uring"
HOMEPAGE="https://github.com/NikoMalik/ls"
SRC_URI="
	https://github.com/NikoMalik/ls/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/ls-${PV}"

LICENSE="Apache-2.0"
# Dependent crate licenses and the glibc linked in
LICENSE+=" LGPL-2.1+ MIT"
SLOT="0"
KEYWORDS="amd64"

DEPEND="sys-libs/glibc[static-libs(+)]"
BDEPEND="app-text/scdoc"

DOCS=( README.md NOTICE )

QA_FLAGS_IGNORED="usr/bin/lsr"

src_compile() {
	cargo_src_compile
	scdoc < docs/lsr.1.scd > lsr.1 || die
}

src_test() {
	# rustc can not build tests with panic=abort from user flags
	(
		RUSTFLAGS+=" -C panic=unwind"
		cargo_src_test
	) || die
}

src_install() {
	cargo_src_install
	doman lsr.1
	einstalldocs
}

