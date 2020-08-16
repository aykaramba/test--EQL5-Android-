# restart app
adb shell am force-stop org.qtproject.example.my
adb shell am start -n org.qtproject.example.my/org.qtproject.qt5.android.bindings.QtActivity

