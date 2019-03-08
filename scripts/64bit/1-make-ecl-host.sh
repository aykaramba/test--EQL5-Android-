# build the host ECL, which will then be used
# to build the cross-compiled Android version
#
# (tested with ECL git from 2019-03-06)

./configure CFLAGS="-g -O2" LDFLAGS="-g -O2" --prefix=`pwd`/ecl-android-host --disable-longdouble CC=clang CXX=clang
make
make install
rm -r build
