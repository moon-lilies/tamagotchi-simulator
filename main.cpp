/*
 * Swarthmore College, CS 40
 * Copyright (c) 2025 Swarthmore College Computer Science Department,
 * Andrew Danner
 * Swarthmore PA
 */
#include "mainwindow.h"
#include <QApplication>
#include <QSurfaceFormat>

/* This is all boilerplate and you likely won't edit 
   this all semester */
int main(int argc, char *argv[]) {
  QApplication a(argc, argv);

  /* Tell Qt we are using OpenGL 4 core profile*/
  QSurfaceFormat format;
  format.setVersion(4, 1);
  format.setProfile(QSurfaceFormat::CoreProfile);
  QSurfaceFormat::setDefaultFormat(format);
  
  MainWindow w;
  w.show();

  return a.exec();
}
