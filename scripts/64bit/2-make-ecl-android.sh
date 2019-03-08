# use the previously built host ECL to build the android version
#
# N.B. the below will only work with NDK >= 19b (using llvm)
#
# (tested with ECL git from 2019-03-06)

export NDK=$ANDROID_NDK_ROOT
export HOST_TAG=linux-x86_64
export TOOLCHAIN=$NDK/toolchains/llvm/prebuilt/$HOST_TAG

export AR=$TOOLCHAIN/bin/aarch64-linux-android-ar
export AS=$TOOLCHAIN/bin/aarch64-linux-android-as
export CC=$TOOLCHAIN/bin/aarch64-linux-android21-clang
export CXX=$TOOLCHAIN/bin/aarch64-linux-android21-clang++
export LD=$TOOLCHAIN/bin/aarch64-linux-android-ld
export RANLIB=$TOOLCHAIN/bin/aarch64-linux-android-ranlib
export STRIP=$TOOLCHAIN/bin/aarch64-linux-android-strip

export ECL_TO_RUN=`pwd`/ecl-android-host/bin/ecl

./configure --host=aarch64-linux-android21 \
            --enable-boehm=included \
            --prefix=`pwd`/ecl-android \
            --with-cross-config=`pwd`/android.cross_config_64
make
make install
