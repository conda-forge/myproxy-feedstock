#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

# The bundled config.sub predates arm64-apple-darwin
cp "${BUILD_PREFIX}"/share/gnuconfig/config.* build-aux/

./configure \
    "--prefix=${PREFIX}" \
    --disable-static \
    "--with-sasl2=${PREFIX}" \
    "--with-kerberos5=${PREFIX}" \
    "--with-openldap=${PREFIX}" \
    "--with-voms=${PREFIX}" \
    LIBS='-ldl' || { cat config.log; exit 1; }

make "-j${CPU_COUNT}"

# Fix hard coded paths in the tests
sed -i "s@/usr/bin/perl@${BUILD_PREFIX}/bin/perl@g" myproxy-test
sed -i 's@/bin/kill@kill@g' myproxy-test

# The tests assume this current directory is on PATH
PATH=$PWD:$PATH make check || { cat ./test-suite.log; exit 1; }

make install
