# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

MY_PN="${PN%-bin}"
MY_TAG="none-manylinux_2_17_x86_64.manylinux2014_x86_64"

inherit python-r1 pypi

DESCRIPTION="An ABI-level Python 3 binding to PDFium"
HOMEPAGE="https://github.com/pypdfium2-team/pypdfium2"
SRC_URI="$(pypi_wheel_url --unpack ${MY_PN} ${PV} py3 ${MY_TAG})"
S="${WORKDIR}"

# easier to grab these from the pdfium releases [1]
# https://github.com/bblanchon/pdfium-binaries/releases
LICENSE="AGG Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 CC-BY-4.0 FTL
	IJG MIT ZLIB icu libpng2 libtiff"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="${PYTHON_DEPS}"
BDEPEND="app-arch/unzip"

QA_PREBUILT="usr/lib/python.*/site-packages/pypdfium_raw/libpdfium.so"

src_install() {
	python_foreach_impl python_domodule \
		"${MY_PN}" "${MY_PN}_cfg" "${MY_PN}_cli" "${MY_PN}_raw"

	# The wheel declares this console script in its entry_points.txt.
	python_foreach_impl python_newscript - "${MY_PN}" <<-EOF
		#!/usr/bin/env python
		import sys
		from ${MY_PN}_cli.__main__ import cli_main

		sys.exit(cli_main())
	EOF
}
