# copy desktop files to android internal storage
adb shell rm -fr /sdcard/my
adb shell mkdir /sdcard/my
adb push lisp /sdcard/my
adb push qml /sdcard/my

# copy files from android internal storage to app directory
adb shell run-as org.qtproject.example.my rm -fr /data/user/0/org.qtproject.example.my/files/lisp
adb shell run-as org.qtproject.example.my rm -fr /data/user/0/org.qtproject.example.my/files/qml
adb shell run-as org.qtproject.example.my cp -r /sdcard/my/lisp /data/user/0/org.qtproject.example.my/files/
adb shell run-as org.qtproject.example.my cp -r /sdcard/my/qml /data/user/0/org.qtproject.example.my/files/

