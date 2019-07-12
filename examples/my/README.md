
### Info

Explaining this example in one sentence could be:

#### Sketching an android app without installing the (gigantic) dev tools

So, this is just a basic skeleton for interactively developing android apps:
it's perfect for playing around, without installing some GB of development
tools first...

If you want to **use the extreme minimum** (that is, **not** installing any of
NDK, SDK, JDK, ECL, Qt5, EQL5-Android - except the sources of this example),
you can just use the
[CL myApp](https://www.dropbox.com/s/ra0ll88voc1yacg/CL%20myApp.apk?dl=0) APK
of this example, plus the standalone
[adb](https://developer.android.com/studio/releases/platform-tools.html)
command line tool for android, and Emacs/Slime on your PC, plus a python 3
installation (or any trivial web server, see script `web-server.sh`).

* connect your device via USB

* run `$ adb forward tcp:4005 tcp:4005` (port of Swank)

* run `$ adb reverse tcp:8080 tcp:8080` (port of web server; requires **android 5**)

* in this directory run `$ ./web-server.sh` or `$ web-server.bat` (requires python 3)

Now start **CL myApp** on android and tap on the REPL switch.

* on the android REPL, eval `:s` (to start Swank)

* on the PC, connect from Slime `M-x slime-connect RET RET`

Now use `lisp/my.lisp` and `qml/my.qml` for development.

* to reload the QML file (after saving the changes) eval `:r` on the PC

![screenshot Emacs/Slime](../../screenshots/sketching.png)

Of course the best QML editor available is **Qt Creator**, allthough the above
QML window uses Emacs and [qml-mode](https://www.emacswiki.org/emacs/qml-mode.el).
In `my.qml` you can of course link to any file or image present on the PC.

In order to evaluate the whole `my.lisp` after restarting the android app, use:

* select all `C-x h`
* eval region `C-c C-r`

**Note**: Sometimes the Slime connection doesn't work the *first time* you try
to connect; just try to connect a second time; if this doesn't work, you
generally need to restart the android app, or sometimes even Emacs.



## BUILD APK

This obviously needs a full installation of all tools.

### Generate ASDF file dependencies

*This is only here to show how to integrate eventually needed ASDF libraries.*

Run:

```
  $ ecl --shell make-ASDF.lisp
```

This is only a **dummy build** in order to collect all file names: it will
collect the complete (recursive on dependencies) list of all the single files
which we will need to cross-compile, and save them in `files.txt`.

--

<span style='color: red'><b>This is a hack</b></span> (of course), but it
seems to be the <span style='color: red'><b>least cumbersome</b></span> of
all the other variants of cross-compiling Quicklisp/ASDF systems to android.

Remember that you only need to do this once (needs to be repeated only
on changes of your Quicklisp/ASDF dependencies).


### Make (cross-compile)

N.B: Always run script `clean-lisp-files.sh` after changing your ECL version!

Being the whole file list already generated in `files.txt`, cross-compiling is
now a trivial task.

**32 bit**

```
  ./1-copy-libs.sh              # copy EQL5, ECL, prebuilt ECL libs (ASDF...)

  ecl-android --shell make.lisp # note 'ecl-android'
  qmake-android my.pro          # note 'qmake-android'
  make
```

**64 bit**

```
  ./1-copy-libs-64.sh              # copy EQL5, ECL, prebuilt ECL libs (ASDF...)

  ecl-android-64 --shell make.lisp
  qmake-android-64 my64.pro        # note 'my64.pro'
  make
```

To force recompilation of all files (e.g. after upgrading ECL), pass `-f`
as last argument to the `ecl-android` command.

If you get strange compile errors from Qt5, just run this before `qmake...`:

```
  rm -fr tmp
  rm Makefile*.*
```



### Build APK file

(Please note that copying the 32/64 Manifest file is only necessary if you
switch from the 32bit build to the 64bit one, or vice versa.)

**32 bit**
```
  cp android-sources/.AndroidManifest-32.xml android-sources/AndroidManifest.xml
  ./2-build-apk.sh
```

**64 bit**
```
  cp android-sources/.AndroidManifest-64.xml android-sources/AndroidManifest.xml
  ./2-build-apk-64.sh
```

This will build the APK, which needs to be copied and installed manually
(the reason is that the `--install` option would uninstall all app files,
including eventual previously installed Quicklisp libs etc.).

In order to set the app icons (3 different resolutions) and the app name
you need to run:

```
  $ qtcreator android-sources/AndroidManifest.xml
```



### APK size

If you wonder why the APK of this example is bigger than the other ones: that's
because it contains all available **Qt5 modules** from EQL5-Android, and also
many of the **QML modules** available (for playing around).
