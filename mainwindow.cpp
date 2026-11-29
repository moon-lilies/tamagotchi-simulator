/*
 * Swarthmore College, CS 40
 * Copyright (c) 2025 Swarthmore College Computer Science Department,
 * Andrew Danner
 * Swarthmore PA
 */

 /* main window boilerplate. You don't need to edit this */
#include "mainwindow.h"
#include "ui_mainwindow.h"

MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent), ui(new Ui::MainWindow) {
  ui->setupUi(this);
}

MainWindow::~MainWindow() { delete ui; }
