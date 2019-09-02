# use the previously built host ECL to build the android version
#
# tested with ndk-r10e standalone toolchain
# requires ANDROID_NDK_TOOLCHAIN_32 to be set

export CC=$ANDROID_NDK_TOOLCHAIN_32/bin/arm-linux-androideabi-gcc
export AR=$ANDROID_NDK_TOOLCHAIN_32/bin/arm-linux-androideabi-ar
export AS=$ANDROID_NDK_TOOLCHAIN_32/bin/arm-linux-androideabi-as
export LD=$ANDROID_NDK_TOOLCHAIN_32/bin/arm-linux-androideabi-ld
export RANLIB=$ANDROID_NDK_TOOLCHAIN_32/bin/arm-linux-androideabi-ranlib
export STRIP=$ANDROID_NDK_TOOLCHAIN_32/bin/arm-linux-androideabi-strip

export ECL_TO_RUN=`pwd`/ecl-android-host/bin/ecl

./configure --host=arm-linux-androideabi \
            --enable-boehm=included \
            --prefix=`pwd`/ecl-android \
            --with-cross-config=`pwd`/src/util/android.cross_config
make
make install
