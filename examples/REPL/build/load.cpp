#include "load.h"
#include <QDir>
#include <QFile>
#include <QLabel>
#include <QLibrary>
#include <QApplication>
#include <QMessageBox>

QT_BEGIN_NAMESPACE

JNI::JNI(QObject* parent, const QString& name) : QObject(parent) {
    setObjectName(name); }

static bool load(const QString& name) {
    QLibrary lib(name);
    return lib.load(); }

int main(int argc, char** argv) {

    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    qputenv("QT_QPA_NO_TEXT_HANDLES", "1"); // no text selection handles/menu (we use our own)

    QApplication qapp(argc, argv);
    JNI javaInterface(&qapp, "JNI");

    // splash pixmap (see "../../../img/logo.png")
    QLabel* splash = new QLabel;
    splash->setPixmap(QPixmap(":/img/logo.png"));
    splash->setAlignment(Qt::AlignCenter);
    splash->show();
    qApp->processEvents();
    splash->deleteLater();

    /*** workaround for android 4.2 etc. ***/

    // pre-load all libs manually, providing the absolute pathname
    QString path(QCoreApplication::applicationDirPath() + "/lib%1.so");
    // try all modules, although they may not be present/needed,
    // just for the sake of not missing a required one
    load(path.arg("ecl"));
    load(path.arg("eql5"));
    load(path.arg("eql5_quick"));
    load(path.arg("eql5_multimedia"));
    load(path.arg("eql5_network"));
    load(path.arg("eql5_sql"));
    load(path.arg("eql5_svg"));

    // we are prepared for eventual updates
    // (the app itself is fully contained in 'libqtapp.so')
    QString update(QDir::homePath() + "/update/libqtapp.so");
    typedef void (*Ini)();
    if(QFile::exists(update)) {
        // update
        QLibrary lib(update);
        Ini ini = (Ini)lib.resolve("ini_CL_REPL"); // N.B. unique ini function name
        if(ini) {
            ini();
            return 0; }
        else {
            QMessageBox::information(0, "Error", "Update could not be loaded."); }}

    // default
    QLibrary lib(path.arg("qtapp"));
    Ini ini = (Ini)lib.resolve("ini_CL_REPL");     // (see above)
    ini();

    return 0; }

QT_END_NAMESPACE
