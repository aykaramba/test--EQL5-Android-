mkdir -p update

# copy app lib
cp android-build/libs/armeabi-v7a/libqtapp.so update/update-sensors.so

# strip
$ANDROID_TOOLCHAIN_32/bin/arm-linux-androideabi-strip update/*.so
