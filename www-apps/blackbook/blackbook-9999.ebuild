# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{14..15} )

inherit git-r3 python-single-r1

DESCRIPTION="Web front end for an LDAP address book"
HOMEPAGE="https://github.com/chrschmidt/blackbook"
EGIT_REPO_URI="https://github.com/chrschmidt/blackbook.git"
EGIT_BRANCH="sipdect-phonebook"

LICENSE="GPL-3+"
SLOT="0"
IUSE="cron test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

RDEPEND="
	${PYTHON_DEPS}
	acct-group/blackbook
	acct-user/blackbook[cron?]
	cron? ( virtual/cron )
	$(python_gen_cond_dep '
		dev-python/apscheduler[${PYTHON_USEDEP}]
		dev-python/authlib[${PYTHON_USEDEP}]
		dev-python/flask[${PYTHON_USEDEP}]
		dev-python/flask-caching[${PYTHON_USEDEP}]
		dev-python/flask-login[${PYTHON_USEDEP}]
		dev-python/flask-mail[${PYTHON_USEDEP}]
		dev-python/flask-migrate[${PYTHON_USEDEP}]
		dev-python/flask-sqlalchemy[${PYTHON_USEDEP}]
		dev-python/flask-wtf[${PYTHON_USEDEP}]
		dev-python/ldap3[${PYTHON_USEDEP}]
		dev-python/phonenumbers[${PYTHON_USEDEP}]
		dev-python/python-dotenv[${PYTHON_USEDEP}]
		dev-python/requests[${PYTHON_USEDEP}]
		dev-python/svgwrite[${PYTHON_USEDEP}]
		dev-python/werkzeug[${PYTHON_USEDEP}]
		www-servers/gunicorn[${PYTHON_USEDEP}]
	')
"
BDEPEND="
	test? (
		${RDEPEND}
		$(python_gen_cond_dep '
			dev-python/pytest[${PYTHON_USEDEP}]
			dev-python/pytest-mock[${PYTHON_USEDEP}]
		')
	)
"

src_test() {
	epytest
}

src_install() {
	local appdir=/usr/share/${PN}

	insinto "${appdir}"
	doins -r app migrations config.py wsgi.py
	python_optimize "${ED}${appdir}"

	# config.py reads .env from its own directory.
	sed -e 's|^DATABASE_URL=.*|DATABASE_URL=sqlite:////var/lib/blackbook/app.db|' \
		env.example > "${T}"/blackbook.env || die
	insinto /etc/${PN}
	doins "${T}"/blackbook.env
	fowners root:blackbook /etc/${PN}/blackbook.env
	fperms 0640 /etc/${PN}/blackbook.env
	dosym -r /etc/${PN}/blackbook.env "${appdir}"/.env

	newinitd contrib/openrc/blackbook.initd ${PN}
	sed -e "s|^BLACKBOOK_DIR=.*|BLACKBOOK_DIR=\"${appdir}\"|" \
		-e "s|^#BLACKBOOK_COMMAND=.*|BLACKBOOK_COMMAND=\"$(python_get_scriptdir)/gunicorn\"|" \
		contrib/openrc/blackbook.confd > "${T}"/blackbook.confd || die
	grep -q '^BLACKBOOK_COMMAND=' "${T}"/blackbook.confd || die "conf.d sed failed"
	newconfd "${T}"/blackbook.confd ${PN}

	dodoc README.md INSTALL.md CHANGES-FORK.md
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Configure Blackbook in ${EROOT}/etc/${PN}/blackbook.env (at least SECRET_KEY,"
		elog "ADMIN_INITIAL_PASS and the LDAP settings), then:"
		elog "  rc-update add ${PN} default && rc-service ${PN} start"
		elog "The database is created in ${EROOT}/var/lib/blackbook on first start."
		elog
		elog "Maintenance commands run as the service user, e.g.:"
		elog "  cd /usr/share/${PN} && su -s /bin/sh blackbook \\"
		elog "    -c 'FLASK_APP=wsgi.py ${EPYTHON} -m flask normalize-phones --dry-run'"
	fi
}
