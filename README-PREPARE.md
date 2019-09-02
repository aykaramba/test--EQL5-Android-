
Try it first!
-------------

If you own an android device (ARM), just try the examples, which can be
downloaded from here:

[Common Lisp and QML for Mobile](https://www.lights-of-holiness.eu/android/)



Acknowledgements
----------------

Prepare for several GB of downloads (1 GB Qt5, 1 GB Android NDK, and a few
other downloads...).

Please note that I'm assuming a 64 bit Linux or VirtualBox image.

This project requires *exactly* the following development environment:
(in order to match the pre-built EQL5 libraries for android)

* ECL 16.1.3 [official release](https://common-lisp.net/project/ecl/static/files/release/ecl-16.1.3.tgz) (not a git snapshot)
* Qt 5.10.1 [linux-x64-android](https://download.qt.io/archive/qt/5.10/5.10.1/)
* Android NDK version 10e

(The desktop EQL5, from which this port originates, is not strictly needed, at
least not to compile android apps; a **host ECL** will be sufficient for
cross-compiling, see below.)

N.B: You will *not* need to build the EQL5 shared libraries for android; the
cross-compiled versions are already included (see `lib/`).
But if you prefer to build them by yourself, please see `build-eql5/`.

Since the included EQL5 android libraries have been built with the above
versions, you're required to have the exact same versions installed.

Please note: EQL5 for android is basically the same as EQL5 for the desktop.

--

The minimum android **API** level (for Qt5) is **16**, which means that the
android device must run at least **version 4.1** (which dates back to 2012).



Step 1: Install all Android development tools
---------------------------------------------

A good description of what you'll need can be found here:

[http://doc.qt.io/qt-5/androidgs.html](http://doc.qt.io/qt-5/androidgs.html)

Please remember to choose this exact **NDK** version: **10e**.

Note that you can skip the 'ant' installation (obsolete, we will use 'gradle'
instead, which will be installed automatically later on).

Also, we don't need Android Studio, so search for **command line tools** on the
SDK download page.

The SDK tools are expected to be found here: `/opt/android/sdk/`: you probably
want to install them in your home dir (for updates), and add a link from the
above location.



Step 2. Build NDK standalone toolchain
--------------------------------------

The scripts and build tools depend on a standalone toolchain, which simplifies
NDK usage. To build it, just copy the following script in your NDK directory
and run it: `scripts/build-standalone-toolchain-32.sh`. 

Export the path in your `~/.bashrc`, something like:

```
  export ANDROID_NDK_TOOLCHAIN_32='/home/username/android/my-ndk10e-toolchain-32'
```



Step 3. Build cross-compiled ECL for Android
--------------------------------------------

Please see also the following project (you will not need it, but you may find
a few useful hints there):

[ecl-android](https://gitlab.common-lisp.net/ecl/ecl-android)

To quickly build the cross-compiled ECL, just use the 2 scripts included in
this project (see `scripts/`).

These scripts follow the steps described in the 'ecl-android' project
mentioned above, with a small modification.

* extract ECL sources (release version 16.1.3) in e.g. `~/ecl`, renaming
  `ecl-16.1.3` to `android`
* copy the 2 scripts from `scripts/` to `~/ecl/android/`
* do (adapt the path to match your NDK directory):

(Optionally you may replace the ECL source file `src/lsp/mislib.lisp` with the
latest file from git for a bugfix in the some time functions.)

```
    $ export ANDROID_NDK_ROOT='/home/username/android/android-ndk-r10e'
```

* run both scripts in order

```
   ./1-make-ecl-host.sh
   ./2-make-ecl-android.sh
```

Now you should have your cross-compiled ECL under `~/ecl/android/ecl-android/`,  
and your host ECL (for cross-compiling) under `~/ecl/android/ecl-android-host/`.



Step 4. Settings in your `~/.bashrc`:
-------------------------------------

* environment variables

```
    JAVA_HOME                : path of your Java jdk
    ANDROID_NDK_ROOT         : path of NDK version (needs to be 10e)
    ANDROID_NDK_TOOLCHAIN_32 : path of NDK standalone toolchain (see above)
    ECL_ANDROID              : path of your cross-compiled ECL
```

* aliases

```
    ecl-android   : exe of host ECL (32 bit) for cross-compiling
    qmake-android : exe of qmake for android arm (included in Qt5)
```

--

Example:

```
  # <snip ~/.bashrc>

  export JAVA_HOME='/home/username/android/jdk1.8.0_131'
  export ANDROID_NDK_ROOT='/home/username/android/android-ndk-r10e'
  export ANDROID_NDK_TOOLCHAIN_32='/home/username/android/my-ndk10e-toolchain-32'
  export ECL_ANDROID='/home/username/ecl/android/ecl-android'

  alias ecl-android='/home/username/ecl/android/ecl-android-host/bin/ecl -norc'
  alias qmake-android='/home/username/Qt5.10.1/5.10.1/android_armv7/bin/qmake'

  # </snip ~/.bashrc>
```

Please don't forget to pass `-norc` to your host ECL (otherwise it could
conflict with your standard ECL compiled files, e.g. ASDF).

--

Now you should be able to build `examples/tic-tac-toe/`.

