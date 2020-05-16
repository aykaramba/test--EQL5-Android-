# Lisp
rm -f *.o                      # package.o
find lisp/ -name "*.o" -delete # all lisp files

# C++
rm -fr tmp
rm -f Makefile*
rm .qmake.stash

# apk
rm -fr android-build
