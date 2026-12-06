# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit
PYTHON_COMPAT=( python3_{14..15} )

inherit distutils-r1 pypi

DESCRIPTION="Flask extension for sending email"
HOMEPAGE="
	https://github.com/pallets-eco/flask-mail/
	https://pypi.org/project/flask-mail/
"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-python/blinker[${PYTHON_USEDEP}]
	dev-python/flask[${PYTHON_USEDEP}]
"
