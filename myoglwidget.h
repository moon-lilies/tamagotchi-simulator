/*
 * Swarthmore College, CS 40
 * Copyright (c) 2025 Swarthmore College Computer Science Department,
 * Andrew Danner
 * Swarthmore PA
 */

#pragma once 
#include <QOpenGLWidget>
#include <QtOpenGL>
#include <QWidget>
#include <QString>
#include <QImage>
#include <QTimer>

/* A custom class for doing OpenGL Things. You'll edit 
   this class frequently. */
class MyOGLWidget : public QOpenGLWidget {

/* Necessary to run autoMOC and convert QT c++ to `normal c++` */
Q_OBJECT

public:
  /* constructor and destructor */
  explicit MyOGLWidget(QWidget* parent = nullptr); 
  virtual ~MyOGLWidget();

signals: 
  /* Update status bar widget */
  void updateStatus(QString);

public slots:
  /* called when the timer times out */
  void timerStep();

  /* reload shaders from disk */
  void reloadShaders();

  void feed();
  void sleep();
  void pet();
  void play();
  void clean();
  void discipline();

  void clearStatusMessage();

/* 
methods defined by the parent QOpenGLWidget Class
https://doc.qt.io/qt-6/qopenglwidget.html
*/
protected:
  void initializeGL(); /* called once per application*/
  void resizeGL(int w, int h); /* called on window resizing events */
  void paintGL(); /* draw! */
  void mousePressEvent(QMouseEvent *event);
  void mouseMoveEvent(QMouseEvent *event);

private:   
  
  /* setup/cleanup buffers for geometry*/
  void createVBOs();
  void destroyVBOs();

  /* setup/cleanup shader programs */
  void createShaders();
  void addShader(const QString &fshaderFile);
  void destroyShaders();

  QTimer *timer;
  float curTime; /* current time in seconds */

  QVector4D mouseInfo; /* mouse info for shader */
  QVector2D mouseClickPos; /* last mouse click position */
  QVector2D mouseDragPos;  /* current mouse drag position */
  bool mouseButtonDown;  /* is mouse button down? */

  unsigned int numVertices;
  QVector2D *vertices; /* geometry to draw */

  QOpenGLTexture *texture; /* texture for image */

  /* VAO required in core profile */
  /* remembers state of VBO, bindings to shaders ahead of drawing*/
  QOpenGLVertexArrayObject *vao;

  QOpenGLBuffer *vboVertices; /* vertex data on GPU */
  
  /* compiled vertex shader on GPU. Ther is only one vertex shader
     for this lab, but multiple fragment shaders/programs */
  QOpenGLShader *vertexShader; 
  
  /* list of compiled fragment shaders on GPU */
  QList<QOpenGLShader *> fragShaders; 
  
  /* list of shader programs on GPU */
  QList<QOpenGLShaderProgram *> shaderPrograms; 

  /* reference to the currently active shader program */
  QOpenGLShaderProgram *currentProgram; 

  // METERS
  int m_pet;
  int m_play;
  int m_clean;
  int m_hunger;
  int m_tired;
  int m_discipline;

  // EVENTS:
  int m_pet_status;
  int m_play_status;
  int m_clean_status;
  int m_feed_status;
  int m_sleep_status; 
  int m_discipline_status;
  int m_death_status;

  // TIMERS:
  float m_pet_timer;
  float m_pet_start;

  float m_play_timer;
  float m_play_start;

  float m_clean_timer;
  float m_clean_start;

  float m_feed_timer;
  float m_feed_start;

  float m_sleep_timer;
  float m_sleep_start;

  float m_discipline_timer;
  float m_discipline_start;

  float m_death_timer;
  float m_death_start;

  // Status message overlap and such
  QTimer *statusClearTimer;
  QString m_currentStatus;
  bool m_hungerWarn;
  bool m_sleepWarn;
  bool m_petWarn;
  bool m_playWarn;
  bool m_cleanWarn;
  bool m_disciplineWarn;
};

