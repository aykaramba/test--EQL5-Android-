This file describes only the bits that are different for **aarch64**. Please
read [README-PREPARE](README-PREPARE.md) first.

The **64bit** version requires *exactly* the following development environment:
(in order to match the pre-built EQL5 64bit libraries for android)

* ECL git commit `41eb59ab467dca456473f08b0533cd5385ea7b4f`
* Qt 5.12.1 [qt-opensource-linux-x64-5.12.1.run](https://download.qt.io/archive/qt/5.12/5.12.1/)
* Android [NDK version 18b](https://developer.android.com/ndk/downloads/older_releases.html)

To get the exact ECL git snapshot from above, do:

* clone current ECL
* run `git reset --hard -q 41eb59ab467dca456473f08b0533cd5385ea7b4f`



Step 1. Build NDK standalone toolchain
--------------------------------------

The scripts and build tools depend on a standalone toolchain, which simplifies
NDK usage. To build it, just copy the following script in your NDK directory
and run it: `scripts/64bit/build-standalone-toolchain-64.sh`. 

Export the path in your `~/.bashrc`, something like:

```
  export ANDROID_NDK_TOOLCHAIN_64='/home/<username>/android/my-ndk18b-toolchain-64'
```



Step 2. Build cross-compiled ECL for Android
--------------------------------------------

* extract the above mentioned ECL sources in e.g. `~/ecl/android-64`
* copy all files from `scripts/64bit/*` to the above ECL source directory
* run script `1-` followed by `2-`

(Optionally you may replace the ECL source file `src/lsp/mislib.lisp` with the
latest file from git for a bugfix in some time functions.)

Now you should have your cross-compiled ECL under
`~/ecl/android-64/ecl-android/`, and your host ECL (for cross-compiling) under
`~/ecl/android-64/ecl-android-host/`.



Step 3. Settings in your `~/.bashrc`:
-------------------------------------

* environment variables

```
    ANDROID_NDK_ROOT         : path to your NDK 
    ANDROID_NDK_TOOLCHAIN_64 : path to your custom NDK toolchain
    ECL_ANDROID_64           : path of your cross-compiled ECL
```

* aliases

```
    ecl-android-64   : exe of host ECL (64 bit) for cross-compiling
    qmake-android-64 : exe of qmake for android arm64 (included in Qt5.12.1)
```

--

Example:

```
  # <snip ~/.bashrc>

  export ANDROID_NDK_ROOT='/home/<username>/android/android-ndk-r18b'
  export ANDROID_NDK_TOOLCHAIN_64='/home/<username>/android/my-ndk18b-toolchain-64'
  export ECL_ANDROID_64='/home/<username>/ecl/android-64/ecl-android'

  alias ecl-android-64='/home/<username>/ecl/android-64/ecl-android-host/bin/ecl -norc'
  alias qmake-android-64='/home/<username>/Qt5.12.1/5.12.1/android_arm64_v8a/bin/qmake'

  # </snip ~/.bashrc>
```

Please don't forget to pass `-norc` to your host ECL (otherwise it could
conflict with your standard ECL compiled files, e.g. ASDF).

--

Now you should be able to build both `examples/REPL/` and `examples/my/`, which
are the only ones prepared to build for `aarch64`.



Note
----

You probably wonder about the completely different ECL/NDK/Qt5 versions for
**32bit** and **64bit** EQL5-Android. This is because it's very difficult to
find combinations that work; I went done several paths to simplify things, but
only the combinations described here worked for me.
