#undef SLOT

#include "main.h"
#include <ecl/ecl.h>
#include <eql5/eql.h>
#include <QApplication>
#include <QTextCodec>
#include <QFileInfo>
#include <QLabel>

extern "C" {
    void ini_app(cl_object);
}

int main(int argc, char** argv) {

    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QApplication qapp(argc, argv);
    //qApp->setOrganizationName("MyTeam");
    //qApp->setOrganizationDomain("my-team.org");
    qApp->setApplicationName(QFileInfo(qApp->applicationFilePath()).baseName());

    // splash pixmap (see "../../../img/logo-watch.png")
    QLabel* splash = new QLabel;
    splash->setPixmap(QPixmap(":/img/logo-watch.png"));
    splash->setAlignment(Qt::AlignCenter);
    splash->show();
    qApp->processEvents();
    splash->deleteLater();

    CBridge c_bridge(&qapp, "c_bridge");
    c_bridge.keepScreenOn();

    QTextCodec* utf8 = QTextCodec::codecForName("UTF-8");
    QTextCodec::setCodecForLocale(utf8);

    EQL eql;
    eql.exec(ini_app);

    CL_CATCH_ALL_BEGIN(ecl_process_env()) {
        QApplication::exec(); }
    CL_CATCH_ALL_END;

    return 0; }
