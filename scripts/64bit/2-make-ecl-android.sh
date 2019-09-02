# use the previously built host ECL to build the android version
#
# requires the ndk-18b standalone toolchain, see:
#   $ <ndk>/build/tools/make_standalone_toolchain.py -h
#
# you need to export ANDROID_NDK_TOOLCHAIN_64 pointing to it

export AR=$ANDROID_NDK_TOOLCHAIN_64/bin/aarch64-linux-android-ar
export AS=$ANDROID_NDK_TOOLCHAIN_64/bin/aarch64-linux-android-as
export CC=$ANDROID_NDK_TOOLCHAIN_64/bin/aarch64-linux-android-clang
export LD=$ANDROID_NDK_TOOLCHAIN_64/bin/aarch64-linux-android-ld
export RANLIB=$ANDROID_NDK_TOOLCHAIN_64/bin/aarch64-linux-android-ranlib
export STRIP=$ANDROID_NDK_TOOLCHAIN_64/bin/aarch64-linux-android-strip

export ECL_TO_RUN=`pwd`/ecl-android-host/bin/ecl

./configure --host=aarch64-linux-android \
            --enable-boehm=included \
            --prefix=`pwd`/ecl-android \
            --with-cross-config=`pwd`/src/util/android-arm64.cross_config
make
make install
