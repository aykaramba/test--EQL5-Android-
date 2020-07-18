
Hack to add not yet officially supported sensors to Qt:

Just copy 'QtActivity.java' to path in 'path.txt' (for Qt 5.13),
alternatively apply patch 'git.diff'.


If you want to add your own sensors, see also files:

../build/main.h                        # call Java from Qt
../lisp/ini.lisp                       # sensor function wrappers
../lisp/heart-rate.lisp                # permissions
../android-sources/AndroidManifest.xml # permissions
