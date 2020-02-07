# use previously built host ECL to build the android version
# requires NDK >= 19

export CC=$ANDROID_NDK_TOOLCHAIN/bin/armv7a-linux-androideabi16-clang
export AR=$ANDROID_NDK_TOOLCHAIN/bin/arm-linux-androideabi-ar
export AS=$ANDROID_NDK_TOOLCHAIN/bin/arm-linux-androideabi-as
export LD=$ANDROID_NDK_TOOLCHAIN/bin/arm-linux-androideabi-ld
export RANLIB=$ANDROID_NDK_TOOLCHAIN/bin/arm-linux-androideabi-ranlib
export STRIP=$ANDROID_NDK_TOOLCHAIN/bin/arm-linux-androideabi-strip

export LDFLAGS="-fuse-ld=bfd"

export ECL_TO_RUN=`pwd`/ecl-android-host/bin/ecl

./configure --host=arm-linux-androideabi \
            --prefix=`pwd`/ecl-android \
            --with-cross-config=`pwd`/src/util/android-arm.cross_config \
            --disable-c99complex
make
make install
