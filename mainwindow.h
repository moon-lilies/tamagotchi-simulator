/*
 * Swarthmore College, CS 40
 * Copyright (c) 2025 Swarthmore College Computer Science Department,
 * Andrew Danner
 * Swarthmore PA
 */
#pragma once

#include <QMainWindow>

/* A wrapper to build the GUI interface from the .ui file
   The .ui file is typically edited in qtcreator  */
namespace Ui {
class MainWindow;
}

class MainWindow : public QMainWindow {
  Q_OBJECT

public:
  explicit MainWindow(QWidget *parent = 0);
  ~MainWindow();

private:
  Ui::MainWindow *ui;
};
