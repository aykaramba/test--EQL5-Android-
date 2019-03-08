TEMPLATE    = subdirs
SUBDIRS     = load app

app.file    = qtapp64.pro
load.file   = load64.pro
app.depends = load
