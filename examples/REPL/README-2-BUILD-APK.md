
### Prepare

You need to prepare your android development environment first, as described
in [README-PREPARE](../../README-PREPARE.md).

(see also [known issues](http://wiki.qt.io/Qt_for_Android_known_issues))



### Notes

This example assumes you already tried `../tic-tac-toe` (more detailed
description).

This app has a variable screen orientation. To make it fixed, you can change
this property in
[android-sources/AndroidManifest.xml](android-sources/AndroidManifest.xml):

```
  android:screenOrientation="portrait"
```



### Generate ASDF file dependencies

*Please note that the included ASDF libs are not needed/used by the REPL;
instead, this is only here to show how to integrate eventually needed ASDF
libraries.*

N.B: This needs to be done only once.

This is only a **dummy build** in order to collect all file names in the
right order, and save the file list for cross-compiling.

Before running it, you need to delete 2 directories.

Change to (the equivalent in your home dir):

```
  $ cd ~/.cache/common-lisp/ecl-16.1.3-unknown-linux-x64/home/username
```

Now delete these 2 dirs:

```
  $ rm -fr eql5-android/examples/REPL
  $ rm -fr quicklisp/dists/quicklisp/software
```

That means *deleting all compiled Quicklisp files* (because of eventual
recursive dependencies).

Now run:

```
  $ cd ~/eql5-android/examples/REPL
  $ ecl --shell make-ASDF.lisp
```

This will collect the complete (recursive on dependencies) list of all the
single files which we will need to cross-compile, and save them in `files.txt`.

--

<span style='color: red'><b>This is a hack</b></span> (of course), but it
seems to be the <span style='color: red'><b>least cumbersome</b></span> of
all the other variants of cross-compiling Quicklisp/ASDF systems to android.

Remember that you only need to do this once (needs to be repeated only
on changes of your Quicklisp/ASDF dependencies).

Keep in mind that you can add eventual new source files manually to
`files.txt`, in order to avoid running the above again.

--

Having said that: if you find a better/simpler way to do the above, by all
means, do it your way!



### Make (cross-compile)

N.B: Always run script `clean-lisp-files.sh` after changing your ECL version!

Being the whole file list already generated in `files.txt`, cross-compiling is
now a trivial task.

**32 bit**

```
  ./1-copy-libs.sh              # copy EQL5, ECL, prebuilt ECL libs (ASDF...)

  ecl-android --shell make.lisp # note 'ecl-android'
  qmake-android repl.pro        # note 'qmake-android'
  make
```

**64 bit**

```
  ./1-copy-libs-64.sh              # copy EQL5, ECL, prebuilt ECL libs (ASDF...)

  ecl-android-64 --shell make.lisp
  qmake-android-64 repl64.pro      # note 'repl64.pro'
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

The following script will build a full version, including all of Qt5 (both
widgets and QML), because the **ministro** service for the Qt libs seems not
to work on some devices:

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

(The above manifest file is a copy of `android-build/AndroidManifest.xml`,
created during the first build of the apk.)



### Desktop notes

To run this example on the desktop, do:

```
  $ eql5 run.lisp
```

N.B: Don't use command line option `-qtpl`, as this would interfere with the
debug dialog.

Please note also that any runtime bug in the Lisp code of this example itself,
when running from a console on the desktop, will cause an **infinite recursion
error loop**; this seems to happen because of the combination of the following:

 * re-binding of all streams
 * debug dialog (circumventing the console debugger)
 * eval running in its own thread

The above means that debugging this example running it directly from a console
on the desktop is not possible: you need to run it from Slime instead (please
see EQL5 Slime docu).



### Reload QML files from android

You can reload the QML files directly from the REPL, editing them on your PC.

Switch to the REPL example directory, and run (after connecting the device
through USB):

```
  $ adb reverse tcp:8080 tcp:8080 # for below; needs android 5
  $ ./web-server.sh               # needs python3
```

Edit e.g. `qml/repl.qml` on the PC and save it; on the android REPL, eval:

```
  (editor:reload-qml)
```

(Reloading is possible because `QQuickView` accepts any URL as source file.)

**Hint**: search the web for `qml-mode` for Emacs, or just use QtCreator,
which is perfect for editing QML files (e.g. `qtcreator my.qml`)



### Slime

Please see [README-SLIME](README-3-SLIME.md)
