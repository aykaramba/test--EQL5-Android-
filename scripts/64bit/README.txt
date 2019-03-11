You'll need:
- a recent ECL (tested with git snapshot from 2019-03-06)
- NDK 18b standalone toolchain; build it using this command:

  $ ~/android/android-ndk-r18b/build/tools/make_standalone_toolchain.py \
  $ --arch arm64 --api 21 \
  $ --install-dir /home/username/android/my-ndk18b-toolchain-64

  Then export the path in your '~/.bashrc':

  export ANDROID_NDK_TOOLCHAIN_64='/home/username/android/my-ndk18b-toolchain-64'

- now run script '1-' followed by '2-'

The above ECL snapshot will fail to finish 'make install', but it will copy
the exe and lib, which is all we need!

Currently a patch is needed:
- run script '2-' until it will fail
- apply 'patch.diff' to 'build/ecl/config-internal.h'
- continue with script '.3-'
