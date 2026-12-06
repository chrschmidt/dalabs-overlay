# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for www-apps/blackbook"
ACCT_USER_ID=-1
ACCT_USER_GROUPS=( blackbook )
ACCT_USER_HOME=/var/lib/blackbook
ACCT_USER_HOME_PERMS=0750

IUSE="cron"

acct-user_add_deps

RDEPEND+="
	cron? ( acct-group/cron )
"

pkg_setup() {
	# Lets the user run maintenance jobs from its own crontab.
	use cron && ACCT_USER_GROUPS+=( cron )
}
