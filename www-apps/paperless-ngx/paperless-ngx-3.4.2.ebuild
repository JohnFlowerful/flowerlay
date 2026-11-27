# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )

inherit edo pnpm python-single-r1 systemd tmpfiles

DESCRIPTION="A community-supported supercharged document management system"
HOMEPAGE="https://github.com/paperless-ngx/paperless-ngx"
SRC_URI="
	https://github.com/paperless-ngx/paperless-ngx/archive/refs/tags/v${PV}.tar.gz -> ${P}-gh.tar.gz
	https://crunchday.io/dist/nodejs/${P}-pnpm-deps.tar.gz
"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE="audit mysql postgres remote-redis +sqlite test"
RESTRICT="!test? ( test )"
REQUIRED_USE="
	${PYTHON_REQUIRED_USE}
	|| ( mysql postgres sqlite )
"

ACCT_DEPEND="
	acct-group/paperless
	acct-user/paperless
"
# unpaper (image cleaning) for OCRmyPDF/paperless-ngx
# hiredis (python wrapper for redis)
# h2 and httpx for gotenberg-client/tika-client
# humanize (dep of flower; we don't need flower, but we do need this)
# pillow-heif provides HEIF/HEIC for OCRmyPDF
# uvloop for granian
# websockets for channels? TODO: find where this really comes from
EXTRA_DEPEND="
	app-text/unpaper

	$(python_gen_cond_dep '
		dev-python/hiredis[${PYTHON_USEDEP}]
		dev-python/h2[${PYTHON_USEDEP}]
		dev-python/httpx[${PYTHON_USEDEP}]
		dev-python/humanize[${PYTHON_USEDEP}]
		dev-python/pillow-heif[${PYTHON_USEDEP}]
		dev-python/uvloop[${PYTHON_USEDEP}]
		dev-python/websockets[${PYTHON_USEDEP}]
	')
"
ALLAUTH_MFA_DEPEND="
	$(python_gen_cond_dep '
		>=dev-python/fido2-1.1.2[${PYTHON_USEDEP}]
		>=dev-python/qrcode-7.0.0[${PYTHON_USEDEP}]
	')
"
RDEPEND="
	${ACCT_DEPEND}
	${ALLAUTH_MFA_DEPEND}
	${EXTRA_DEPEND}
	${PYTHON_DEPS}
	$(python_gen_cond_dep '
		>=dev-python/babel-2.17[${PYTHON_USEDEP}]
		>=dev-python/celery-5.6.2[${PYTHON_USEDEP}]
		>=dev-python/channels-4.2[${PYTHON_USEDEP}]
		>=dev-python/channels-redis-4.2[${PYTHON_USEDEP}]
		>=dev-python/concurrent-log-handler-0.9.25[${PYTHON_USEDEP}]
		>=dev-python/dateparser-1.4[${PYTHON_USEDEP}]
		>=dev-python/django-5.2.18[${PYTHON_USEDEP}]
		<dev-python/django-6.0[${PYTHON_USEDEP}]
		>=dev-python/django-allauth-65.20.0[${PYTHON_USEDEP}]
		>=dev-python/django-cachalot-2.9.0[${PYTHON_USEDEP}]
		>=dev-python/django-compression-middleware-0.5.0[${PYTHON_USEDEP}]
		>=dev-python/django-cors-headers-4.9.0[${PYTHON_USEDEP}]
		>=dev-python/django-extensions-4.1[${PYTHON_USEDEP}]
		>=dev-python/django-filter-26.2[${PYTHON_USEDEP}]
		<dev-python/django-filter-27.0[${PYTHON_USEDEP}]
		>=dev-python/django-guardian-3.5.2[${PYTHON_USEDEP}]
		<dev-python/django-guardian-3.6.0[${PYTHON_USEDEP}]
		>=dev-python/django-multiselectfield-1.0.1[${PYTHON_USEDEP}]
		>=dev-python/django-rich-2.2.0[${PYTHON_USEDEP}]
		>=dev-python/django-soft-delete-1.0.18[${PYTHON_USEDEP}]
		>=dev-python/django-treenode-0.24[${PYTHON_USEDEP}]
		>=dev-python/djangorestframework-3.16.0[${PYTHON_USEDEP}]
		>=dev-python/drf-spectacular-0.30[${PYTHON_USEDEP}]
		>=dev-python/drf-spectacular-sidecar-2026.10.1[${PYTHON_USEDEP}]
		<dev-python/drf-spectacular-sidecar-2026.11.0[${PYTHON_USEDEP}]
		>=dev-python/drf-writable-nested-0.7.1[${PYTHON_USEDEP}]
		>=dev-python/filelock-3.32.0[${PYTHON_USEDEP}]
		<dev-python/filelock-4.3.0[${PYTHON_USEDEP}]
		>=dev-python/gotenberg-client-1.0.0[${PYTHON_USEDEP}]
		>=dev-python/httpx-oauth-0.17.0[${PYTHON_USEDEP}]
		>=dev-python/ijson-3.5.1[${PYTHON_USEDEP}]
		>=dev-python/imap-tools-1.14.0[${PYTHON_USEDEP}]
		<dev-python/imap-tools-1.16.0[${PYTHON_USEDEP}]
		>=dev-python/jinja2-3.1.6[${PYTHON_USEDEP}]
		>=dev-python/langdetect-1.0.9[${PYTHON_USEDEP}]
		>=dev-python/pathvalidate-3.3.1[${PYTHON_USEDEP}]
		>=dev-python/pdf2image-1.17.0[${PYTHON_USEDEP}]
		>=dev-python/python-dateutil-2.9.0[${PYTHON_USEDEP}]
		>=dev-python/python-dotenv-1.2.1[${PYTHON_USEDEP}]
		>=dev-python/python-gnupg-0.5.4[${PYTHON_USEDEP}]
		>=dev-python/python-ipware-3.0.0[${PYTHON_USEDEP}]
		>=dev-python/python-magic-0.4.27[${PYTHON_USEDEP}]
		>=dev-python/rapidfuzz-3.14.5[${PYTHON_USEDEP}]
		>=dev-python/redis-6.4.0[${PYTHON_USEDEP}]
		>=dev-python/regex-2026.7.19[${PYTHON_USEDEP}]
		>=dev-python/scikit-learn-1.8.0[${PYTHON_USEDEP}]
		>=dev-python/setproctitle-1.3.4[${PYTHON_USEDEP}]
		>=dev-python/tantivy-0.26.0[${PYTHON_USEDEP}]
		>=dev-python/tika-client-1.0.0[${PYTHON_USEDEP}]
		>=dev-python/turbohtml-1.15.3[${PYTHON_USEDEP}]
		>=dev-python/watchfiles-1.2.0[${PYTHON_USEDEP}]
		>=dev-python/whitenoise-6.11[${PYTHON_USEDEP}]
		>=dev-python/whoosh-compat-0.3.0[${PYTHON_USEDEP}]
		>=media-libs/zxing-cpp-3.1.0[python,${PYTHON_USEDEP}]
		>=www-servers/granian-2.7.0[${PYTHON_USEDEP}]
		<www-servers/granian-2.9.0[${PYTHON_USEDEP}]
	')
	>=app-text/OCRmyPDF-17.12.0
	<app-text/OCRmyPDF-17.13.0
	app-text/poppler[utils]
	media-gfx/imagemagick[xml]
	media-gfx/optipng
	media-libs/jbig2enc
	audit? (
		$(python_gen_cond_dep '
			>=dev-python/django-auditlog-3.4.1[${PYTHON_USEDEP}]
		')
	)
	mysql? (
		>=dev-python/mysqlclient-2.2.7
		<dev-python/mysqlclient-2.4.0
	)
	postgres? (
		$(python_gen_cond_dep '
			>=dev-python/psycopg-3.3.4[native-extensions,${PYTHON_USEDEP}]
		')
	)
	!remote-redis? ( dev-db/redis )
"
BDEPEND="
	app-misc/jq
	test? (
		$(python_gen_cond_dep '
			dev-python/anyio
			>=dev-python/factory-boy-3.3.1
			>=dev-python/faker-40.36
			<dev-python/faker-40.40
			dev-python/imagehash
			>=dev-python/pytest-django-4.12[${PYTHON_USEDEP}]
			<dev-python/pytest-django-4.15[${PYTHON_USEDEP}]
			>=dev-python/pytest-env-1.8.1
			dev-python/pytest-httpx
			>=dev-python/pytest-mock-3.17.0
			>=dev-python/pytest-rerunfailures-16.4
			dev-python/pytest-sugar
			>=dev-python/pytest-xdist-3.8.0
			>=dev-python/time-machine-2.13
		')
	)
"

# jq -r '.projects["paperless-ui"].i18n.locales | keys[]' src-ui/angular.json | xargs -n 10
# found=""; while IFS= read -r l; do grep -qw "^$l -" /var/db/repos/gentoo/profiles/desc/l10n.desc && found+="$l "; done < <(jq -r '.projects["paperless-ui"].i18n.locales | keys[]' src-ui/angular.json); echo "$found" | xargs -n 10

# associative arrays to map angular's lang + region tags to ones gentoo expects
# for its use flags
#PNGX_LOCALES_USE[pngx_tag]=gentoo_tag
declare -A PNGX_LOCALES_USE
# en-US is the sourceLocale and is therefore missing from the locales object in
# angular.json. don't forget to include it
PNGX_LOCALES=( en-US )
PNGX_LOCALES+=(
	af-ZA ar-AR be-BY bg-BG ca-ES cs-CZ da-DK de-DE el-GR en-GB
	es-ES fa-IR fi-FI fr-FR hu-HU id-ID it-IT ja-JP ko-KR lb-LU
	nl-NL no-NO pl-PL pt-BR pt-PT ro-RO ru-RU sk-SK sl-SI sr-CS
	sv-SE tr-TR uk-UA vi-VN zh-CN zh-TW
)
# django will fallback to en-US, so make sure to include it independently of
# the user's l10n USE
PNGX_USER_LOCALES=( en-US )

pngx_set_globals() {
	local PNGX_KEEP_REGION=(
		de-DE en-GB en-US es-ES pt-BR pt-PT zh-CN zh-TW
	)

	local tag xflag
	for tag in "${PNGX_LOCALES[@]}"; do
		if has "${tag}" "${PNGX_KEEP_REGION[@]}"; then
			xflag=${tag}
		else
			xflag=${tag%%-*}
		fi

		[[ "${tag}" == "en-US" ]] || IUSE+=" l10n_${xflag/[_@]/-}"
		PNGX_LOCALES_USE[${tag}]=${xflag/[_@]/-}
	done
}
pngx_set_globals

PNPM_PROJECT_DIR="${S}/src-ui"
PNPM_BUILD_FLAGS=( "--configuration=production" )
PNPM_BUILD_SCRIPT="build"

EPYTEST_PLUGINS=( anyio pytest-{django,env,httpx,mock,rerunfailures,sugar,xdist} )
#EPYTEST_IGNORE=(
	#src/paperless/tests/parsers/test_remote_parser.py
#)
#EPYTEST_DESELECT=(
	# webhook delivery to a real remote host (paperless-ngx.com)
	#src/documents/tests/test_workflows.py::TestWebhookSend::test_send_webhook_data_or_json
	# needs sqlite-vec (AI stack, not packaged)
	#src/documents/tests/test_api_app_config.py::TestApiAppConfig::test_update_llm_embedding_model_triggers_rebuild
	# needs pillow HEIF support (ocrmypdf[heic] extra, not packaged)
	#src/paperless/tests/parsers/test_tesseract_parser.py::TestParserFileTypes::test_heic
#)

pkg_setup() {
	local tag
	for tag in "${PNGX_LOCALES_USE[@]}"; do
		# en-US is not defined as a l10n USE
		[[ "${tag}" == "en-US" ]] && continue

		if use "l10n_${tag}"; then
			PNGX_USER_LOCALES+=( "${tag}" )
		fi
	done

	python-single-r1_pkg_setup
}

src_prepare() {
	default

	cp paperless.conf.example paperless.conf || die
	sed \
		-e "s|#PAPERLESS_CONSUMPTION_DIR=../consume|PAPERLESS_CONSUMPTION_DIR=/var/lib/paperless/consume|" \
		-e "s|#PAPERLESS_DATA_DIR=../data|PAPERLESS_DATA_DIR=/var/lib/paperless/data|" \
		-e "s|#PAPERLESS_MEDIA_ROOT=../media|PAPERLESS_MEDIA_ROOT=/var/lib/paperless/media|" \
		-e "s|#PAPERLESS_STATICDIR=../static|PAPERLESS_STATICDIR=/usr/share/paperless/static|" \
		-e "s|#PAPERLESS_CONVERT_TMPDIR=/var/tmp/paperless|PAPERLESS_CONVERT_TMPDIR=/var/lib/paperless/tmp|" \
		-i "paperless.conf" || die "Cannot update paperless.conf"

	cat >> "paperless.conf" <<- EOF

	# Custom
	# PAPERLESS_BIND_ADDR=::
	# PAPERLESS_PORT=8000
	# PAPERLESS_WEBSERVER_WORKERS=1

	PAPERLESS_AUDIT_LOG_ENABLED=$(use audit && echo true || echo false)
	# See https://github.com/paperless-ngx/paperless-ngx/discussions/9920
	OMP_NUM_THREADS=1
	EOF

	# warning: locale jank below

	# remove uneeded locales, saving about 800MB of disk space. essentially this
	# means undoing the steps listed in [1]
	# note: 
	# [1]: https://github.com/paperless-ngx/paperless-ngx/blob/dev/docs/development.md#localization
	local tag tags_list
	for tag in "${!PNGX_LOCALES_USE[@]}"; do
		local flag=${PNGX_LOCALES_USE[${tag}]}
		# avoid hasuse to skip another en-us carve-out
		if has "${flag}" "${PNGX_USER_LOCALES[@]}"; then
			tags_list+=( "${tag}" )
		fi
	done

	# patch settings files
	# use lowercase tags for django related patching
	local tags_csv
	tags_csv=$(IFS=,; echo "${tags_list[*],,}")

	# django
	edo "${EPYTHON}" "${FILESDIR}/patch-pngx-locales.py" \
		--op django \
		--tags "${tags_csv}" \
		src/paperless/settings/__init__.py

	# typescript
	edo "${EPYTHON}" "${FILESDIR}/patch-pngx-locales.py" \
		--op typescript \
		--tags "${tags_csv}" \
		src-ui/src/app/services/settings.service.ts

	# this part isn't necessary from a user's perspective. these files contain 
	# formatting info for time, dates, currencies etc.
	# rebuild tags_csv to handle the carve-out for zh-TW and en-US
	tags_csv=""
	local t
	for t in "${tags_list[@]}"; do
		case ${t} in
			zh-TW) t=zh-Hant ;;
			en-US) continue ;;
		esac
		tags_csv+="${tags_csv:+,}${t}"
	done
	edo "${EPYTHON}" "${FILESDIR}/patch-pngx-locales.py" \
		--op regdata \
		--tags "${tags_csv}" \
		src-ui/src/main.ts

	# adjust the production build config in angular.json
	local json
	json=$(jq -n --args '$ARGS.positional' -- "${tags_list[@]}") || die

	jq --argjson tags "${json}" \
		'.projects["paperless-ui"].architect.build.configurations.production.localize = $tags' \
		src-ui/angular.json > angular.json.new || die
	mv angular.json.new src-ui/angular.json || die

	# delete uneeded django locale data
	local fargs
	for tag in "${tags_list[@]}"; do
		fargs+=( ! -name "${tag/-/_}" )
	done
	find "src/locale" -mindepth 1 -maxdepth 1 "${fargs[@]}" -exec rm -rf -- {} + || die

	einfo "Prepared for languages: ${PNGX_USER_LOCALES[*]}"
}

src_compile() {
	# use ci mode to fix output issue caused by build script
	local -x CI=true
	pnpm_src_compile

	local -x PAPERLESS_CONFIGURATION_PATH=paperless.conf.example

	PAPERLESS_AUDIT_LOG_ENABLED=$(use audit && echo true || echo false)
	export PAPERLESS_AUDIT_LOG_ENABLED
	export PAPERLESS_SECRET_KEY="ci-release-not-a-real-secret"

	edo "${EPYTHON}" src/manage.py compilemessages
	edo "${EPYTHON}" src/manage.py collectstatic --no-input --clear
}

src_install() {
	einstalldocs

	# Install service files
	systemd_newunit "${FILESDIR}"/paperless-webserver.service paperless-webserver.service
	systemd_newunit "${FILESDIR}"/paperless-scheduler.service paperless-scheduler.service
	systemd_newunit "${FILESDIR}"/paperless-consumer.service paperless-consumer.service
	systemd_newunit "${FILESDIR}"/paperless-task-queue.service paperless-task-queue.service
	systemd_newunit "${FILESDIR}"/paperless.target paperless.target
	if use remote-redis; then
		sed -e '/redis\.service/d' -i ./*.service "${D}$(systemd_get_systemunitdir)/*.service"
	fi

	# Install paperless files
	insinto /usr/share/paperless
	doins -r docs src static
	rm -rf "${ED}"/usr/share/paperless/src/*/tests || die

	insinto /etc
	doins paperless.conf
	fowners root:paperless /etc/paperless.conf
	fperms 640 /etc/paperless.conf

	newtmpfiles "${FILESDIR}"/paperless.tmpfiles paperless.conf

	# Set directories
	for dir in consume data media tmp; do
		keepdir /var/lib/paperless/${dir}
		fowners paperless:paperless /var/lib/paperless/${dir}
		case "${dir}" in
			data) fperms 700 /var/lib/paperless/${dir} ;;
			*)    fperms 750 /var/lib/paperless/${dir} ;;
		esac
	done

	# Main executable
	fperms 755 "/usr/share/paperless/src/manage.py"
	dosym -r "/usr/share/paperless/src/manage.py" "/usr/bin/paperless-manage"
}

src_test() {
	local -x PAPERLESS_CONFIGURATION_PATH="${S}/paperless.conf.example"
	local -x PAPERLESS_DATA_DIR="${T}/data"
	local -x PAPERLESS_MEDIA_ROOT="${T}/media"
	local -x PAPERLESS_CONSUMPTION_DIR="${T}/consume"
	local -x PAPERLESS_CONVERT_TMPDIR="${T}/convert-tmp"

	epytest
}

# todo: some warning about removing use flags causing the stale settings from
# the database to break the ui (404)
# sqlite3 db.sqlite3 "SELECT json_extract(settings, '\$.language') FROM documents_uisettings;"
pkg_postinst() {
	tmpfiles_process paperless.conf
	elog "To complete the installation of paperless, edit /etc/paperless.conf file and"
	elog "* Create the database"
	elog "  sudo -u paperless paperless-manage migrate"
	elog "* Create a super user account with"
	elog "  sudo -u paperless paperless-manage createsuperuser"
	elog " "
	elog "After each update of paperless, you should run migration with"
	elog "  sudo -u paperless paperless-manage migrate"
	elog " "
	elog "Paperless services can be (re)started together with"
	elog "  sudo systemctl (re)start paperless.target"
	elog " "
	elog "If you are upgrading from <paperless-ngx-3.0 check below docs"
	elog "https://docs.paperless-ngx.com/migration-v3/"
}
