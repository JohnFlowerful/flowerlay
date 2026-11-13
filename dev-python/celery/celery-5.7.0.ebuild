# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{13..14} )

inherit bash-completion-r1 distutils-r1 optfeature pypi

MY_PV="${PV/_/}"
DESCRIPTION="Asynchronous task queue/job queue based on distributed message passing"
HOMEPAGE="
	https://celeryproject.org/
	https://pypi.org/project/celery/
	https://github.com/celery/celery
"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"
IUSE="examples"

# note: celery's upstream likes to pin test deps to specific versions, some
# of which are no longer in gentoo's tree
KOMBU_DEPEND="
	dev-python/redis[${PYTHON_USEDEP}]
	dev-python/pymongo[${PYTHON_USEDEP}]
	dev-python/pyyaml[${PYTHON_USEDEP}]
	dev-python/msgpack[${PYTHON_USEDEP}]
"
RDEPEND="
	>=dev-python/billiard-4.3.2[${PYTHON_USEDEP}]
	>=dev-python/kombu-5.7.0[${PYTHON_USEDEP}]
	>=dev-python/vine-5.1.0[${PYTHON_USEDEP}]
	<dev-python/vine-6.0.0[${PYTHON_USEDEP}]
	>=dev-python/click-8.3.1[${PYTHON_USEDEP}]
	<dev-python/click-9.0.0[${PYTHON_USEDEP}]
	>=dev-python/click-didyoumean-0.3.1[${PYTHON_USEDEP}]
	>=dev-python/click-repl-0.4.1[${PYTHON_USEDEP}]
	>=dev-python/click-plugins-1.1.1.2[${PYTHON_USEDEP}]
	>=dev-python/python-dateutil-2.9.0_p0[${PYTHON_USEDEP}]
	dev-python/tzlocal[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		$(python_gen_impl_dep 'ncurses(+)')
		${KOMBU_DEPEND}
		>=dev-python/freezegun-1.5.5[${PYTHON_USEDEP}]
		>=dev-python/boto3-1.43.113[${PYTHON_USEDEP}]
		>=dev-python/moto-5.2.3[${PYTHON_USEDEP}]
		>=dev-python/cryptography-50.0.2[${PYTHON_USEDEP}]
		<=dev-python/elasticsearch-9.5.1-r0[${PYTHON_USEDEP}]
		<=dev-python/elastic-transport-9.4.2-r0[${PYTHON_USEDEP}]
		>=dev-python/pycurl-7.45.4[${PYTHON_USEDEP}]
		>=dev-python/python-memcached-1.61[${PYTHON_USEDEP}]
		>=dev-python/tblib-3.2.2[${PYTHON_USEDEP}]
		>=sci-astronomy/pyephem-4.2.1[${PYTHON_USEDEP}]
		dev-python/greenlet[${PYTHON_USEDEP}]
	)
	doc? (
		dev-python/docutils[${PYTHON_USEDEP}]
		dev-python/jinja2[${PYTHON_USEDEP}]
		dev-python/sphinx[${PYTHON_USEDEP}]
		dev-python/sqlalchemy[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( pytest-{celery,click,order,rerunfailures,subtests,timeout} )
EPYTEST_XDIST=1
EPYTEST_IGNORE=(
	# Disable backends
	t/unit/backends/test_gcs.py
	t/unit/backends/test_azureblockblob.py
)
EPYTEST_DESELECT=(
	# Requires dev-python/pyramid-celery
	t/unit/app/test_preload_cli.py::test_preload_options
)
distutils_enable_tests pytest

distutils_enable_sphinx docs \
	'>=dev-python/sphinx-celery-2.1.1' \
	'>=dev-python/sphinx-click-6.0.0'

python_install_all() {
	# Main celeryd init.d and conf.d
	newinitd "${FILESDIR}/celery.initd-r2" celery
	newconfd "${FILESDIR}/celery.confd-r2" celery

	if use examples; then
		docinto examples
		dodoc -r examples/.
		docompress -x "/usr/share/doc/${PF}/examples"
	fi

	newbashcomp extra/bash-completion/celery.bash "${PN}"

	distutils-r1_python_install_all
}

pkg_postinst() {
	# only these are packaged. for a complete list see [1]
	# [1]: https://github.com/celery/celery/blob/main/setup.py#L12
	optfeature "auth support" dev-python/pyopenssl
	optfeature "aws support" dev-python/boto3
	optfeature "brotli support" dev-python/brotlicffi
	optfeature "cryptography support" dev-python/cryptography
	optfeature "django support" dev-python/django
	optfeature "memcache support" dev-python/python-memcached
	optfeature "mongodb support" dev-python/pymongo
	optfeature "msgpack support" dev-python/msgpack
	optfeature "pydantic support" dev-python/pydantic
	optfeature "redis support" dev-db/redis dev-python/redis-py
	optfeature "sqlalchemy support" dev-python/sqlalchemy
	optfeature "tblib support" dev-python/tblib
	optfeature "yaml support" dev-python/pyyaml
	optfeature "zstd support" dev-python/zstd
}
