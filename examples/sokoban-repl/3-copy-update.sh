mkdir -p update

# copy app lib
cp android-build/libs/armeabi-v7a/libqtapp.so update/update-sokoban.so

# strip
$ANDROID_NDK_TOOLCHAIN_32/bin/arm-linux-androideabi-strip update/*.so
