# ECL, EQL5 libs

rm -fr   android-sources/libs/armeabi-v7a
mkdir -p android-sources/libs/arm64-v8a

cp ../../lib64/libeql5.so            android-sources/libs/arm64-v8a/
cp ../../lib64/libeql5_quick.so      android-sources/libs/arm64-v8a/
cp ../../lib64/libeql5_multimedia.so android-sources/libs/arm64-v8a/
cp ../../lib64/libeql5_network.so    android-sources/libs/arm64-v8a/
cp ../../lib64/libeql5_sql.so        android-sources/libs/arm64-v8a/
cp ../../lib64/libeql5_svg.so        android-sources/libs/arm64-v8a/
cp ../../lib64/libcrypto.so          android-sources/libs/arm64-v8a/
cp ../../lib64/libssl.so             android-sources/libs/arm64-v8a/
cp $ECL_ANDROID_64/lib/libecl.so     android-sources/libs/arm64-v8a/

# all prebuilt ECL libs (ASDF etc.)

mkdir -p android-sources/assets/lib/encodings

rm android-sources/assets/lib/*.fas

cp $ECL_ANDROID_64/lib/ecl-16.1.3/*.asd       android-sources/assets/lib/
cp $ECL_ANDROID_64/lib/ecl-16.1.3/*.fas       android-sources/assets/lib/
cp $ECL_ANDROID_64/lib/ecl-16.1.3/*.doc       android-sources/assets/lib/
cp $ECL_ANDROID_64/lib/ecl-16.1.3/encodings/* android-sources/assets/lib/encodings/

# strip

$ANDROID_NDK_TOOLCHAIN_64/bin/aarch64-linux-android-strip android-sources/assets/lib/*.fas

# a Swank version (with a small patch) that is guaranteed to work on android

mkdir -p android-sources/assets/lib/quicklisp/local-projects

rm -fr            android-sources/assets/lib/quicklisp/local-projects/slime
cp -r ../../slime android-sources/assets/lib/quicklisp/local-projects/
