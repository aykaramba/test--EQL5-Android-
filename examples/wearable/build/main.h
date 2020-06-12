#ifndef MAIN_H
#define MAIN_H

#include <QtAndroid> 
#include <QAndroidJniEnvironment>

QT_BEGIN_NAMESPACE

class CBridge : public QObject {
    Q_OBJECT
public:
    CBridge(QObject* parent, const QString& name) : QObject(parent) {
        setObjectName(name); }

    Q_INVOKABLE void keepScreenOn() {
        QtAndroid::runOnAndroidThread([]{
            QAndroidJniObject activity = QtAndroid::androidActivity();
            if(activity.isValid()) {
                QAndroidJniObject window = activity.callObjectMethod("getWindow", "()Landroid/view/Window;");
                if(window.isValid()) {
                    const int FLAG_KEEP_SCREEN_ON = 128;
                    window.callMethod<void>("addFlags", "(I)V", FLAG_KEEP_SCREEN_ON); }}
            QAndroidJniEnvironment env;
            if(env->ExceptionCheck()) {
                env->ExceptionClear(); }}); }
};

QT_END_NAMESPACE

#endif
