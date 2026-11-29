/*
 * Swarthmore College, CS 40
 * Copyright (c) 2025 Swarthmore College Computer Science Department,
 * Andrew Danner
 * Swarthmore PA
 */

#include "myoglwidget.h"
#include <QFileDialog>
#include <QDir>
#include <QMessageBox> // for infoPopup


MyOGLWidget::MyOGLWidget(QWidget* parent) 
  : QOpenGLWidget(parent) 
{
  currentProgram = nullptr;
  vertexShader = nullptr;
  vboVertices = nullptr;
  vao = nullptr;
  texture = nullptr;
  numVertices = 4;
  curTime = 0.0f;

  /*
  vertex order for triangle strip:
  2 --- 3
  | \   |
  |  \  |
  |   \ |
  0 --- 1
  */

  /* buffer for geometry only */
  vertices = new QVector2D[numVertices];
  /* geometry vertices in clip space */
  vertices[0] = QVector2D(-1.0, -1.0);
  vertices[1] = QVector2D(1.0, -1.0);
  vertices[2] = QVector2D(-1.0, 1.0);
  vertices[3] = QVector2D(1.0, 1.0);

  timer = new QTimer(this);
  connect(timer, &QTimer::timeout, this, &MyOGLWidget::timerStep);
  timer->start(20); // timeout every 20 ms
  
  setMouseTracking(true); // enable mouse move events without button presses

  // Status message stuff
  statusClearTimer = new QTimer(this);
  statusClearTimer->setSingleShot(true);
  connect(statusClearTimer, &QTimer::timeout, this,
    &MyOGLWidget::clearStatusMessage);
  m_currentStatus = "";
  m_hungerWarn = false;
  m_sleepWarn = false;
  m_petWarn = false;
  m_playWarn = false;
  m_cleanWarn = false;
  m_disciplineWarn = false;
  
  m_pet = 600;
  m_play = 500;
  m_clean = 1250;
  m_hunger = 400;
  m_tired = 1000;
  m_discipline = 1500;
}

void MyOGLWidget::timerStep() {
  curTime += 0.02; // 20 ms

  if (m_death_status == 1) {
    update();
    return;
  }

  if (m_feed_status == 0) {
    m_hunger -= .02;
    if (m_hunger < 0) {
      m_hunger = 0;
    }
  }

  if (m_sleep_status == 0) {
    m_tired -= .02;
    if (m_tired < 0) {
      m_tired = 0;
    }
  }

  if (m_pet_status == 0) {
    m_pet -= .02;
    if (m_pet < 0) {
      m_pet = 0;
    }
  } 

  if (m_play_status == 0) {
    m_play -= .02;
    if (m_play < 0) {
      m_play = 0;
    }
  }

  if (m_clean_status == 0) {
    m_clean -= .02;
    if (m_clean < 0) {
      m_clean = 0;
    }
  }

  if (m_discipline_status == 0) {
    m_discipline -= .02;
    if (m_discipline < 0) {
      m_discipline = 0;
    }
  }

  QString msg;

  // DEATH LOGIC
  if (m_death_status == 0 && m_hunger == 0.0 && m_tired == 0.0 && m_pet == 0.0 
    && m_play == 0.0 && m_clean == 0.0 && m_discipline == 0.0) {
      m_death_status = 1;
      m_death_start = curTime;
      msg = "GAME OVER! Your pet died.";
  }

  // STATUS LOGIC
  const int duration = 3000;

  if (m_hunger < 250 && !m_hungerWarn) {
    msg = "Your pet is hungry!";
    m_hungerWarn = true;
  } else if (m_tired < 250 && !m_sleepWarn) {
    msg = "Your pet is tired!";
    m_sleepWarn = true;
  } else if (m_pet < 250 && !m_petWarn) {
    msg = "Your pet wants attention!";
    m_petWarn = true;
  } else if (m_play < 250 && !m_playWarn) {
    msg = "Your pet wants to play!";
    m_playWarn = true;
  } else if (m_clean < 250 && !m_cleanWarn) {
    msg = "Your pet needs cleaning!";
    m_cleanWarn = true;
  } else if (m_discipline < 250 && !m_disciplineWarn) {
    msg = "Your pet is misbehaving!";
    m_disciplineWarn = true;
  }

  if (!msg.isEmpty()) {
    // Only update if message changes
    if (msg != m_currentStatus) {
      m_currentStatus = msg;
      emit updateStatus(msg);
    }
    statusClearTimer->start(duration);
  }

  update(); // trigger a repaint
}

void MyOGLWidget::clearStatusMessage() {
  m_currentStatus.clear();
  emit updateStatus("");
}

void MyOGLWidget::feed() {
  qDebug() << "feed";
  m_hunger = 1000;
  m_feed_status = 1;
  m_feed_start = curTime;
  currentProgram->setUniformValue("being_fed", m_feed_status);
  // qDebug() << m_hunger;
  update();
}

void MyOGLWidget::pet() {
  qDebug() << "pet";
  m_pet = 1000;
  m_pet_status = 1;
  m_pet_start = curTime;
  currentProgram->setUniformValue("being_pet", m_pet_status);
  //qDebug() << m_pet;
  update();
}

void MyOGLWidget::play() {
  qDebug() << "play";
  m_play = 1000;
  m_play_status = 1;
  m_play_start = curTime;
  currentProgram->setUniformValue("playing", m_play_status);
  update();
}

void MyOGLWidget::clean() {
  qDebug() << "clean";
  m_clean = 1000;
  m_clean_status = 1;
  m_clean_start = curTime;
  currentProgram->setUniformValue("being_cleaned", m_clean_status);
  update();
}

void MyOGLWidget::discipline() {
  qDebug() << "discipline";
  m_discipline = 1000;
  m_discipline_status = 1;
  m_discipline_start = curTime;
  currentProgram->setUniformValue("being_disciplined", m_discipline_status);
  currentProgram->setUniformValue("discipline_start_time", m_discipline_start);
  update();
}

void MyOGLWidget::sleep() {
  qDebug() << "sleep";
  m_tired = 1000;
  m_sleep_status = 1;
  m_sleep_start = curTime;
  currentProgram->setUniformValue("sleeping", m_sleep_status);
  // qDebug() << m_tired;
  update();
}

/* one time setup for OpenGL context */
void MyOGLWidget::initializeGL() {

  glEnable(GL_TEXTURE_2D);
  
  /* white */
  glClearColor(1.0f, 1.0f, 1.0f, 1.0f);

  if (!texture) { /* create a default texture */
    texture = new QOpenGLTexture(QImage("data/ponies.jpg").mirrored());
    texture->setWrapMode(QOpenGLTexture::Repeat);
    texture->bind();
  }

  createShaders();  
  createVBOs();

  m_feed_status = 0;
  m_feed_timer = 3; //animation is 3 seconds long

  m_sleep_status = 0;
  m_sleep_timer = 5; //animation is 5 seconds long

  m_pet_status = 0;
  m_pet_timer = 3;

  m_play_status = 0;
  m_play_timer = 3.2;

  m_clean_status = 0;
  m_clean_timer = 3;

  m_discipline_status = 0;
  m_discipline_timer = 4;

  m_death_status = 0;
  m_death_timer = 6;
}

/* Called on window resizing events */
void MyOGLWidget::resizeGL(int w, int h) {
  glViewport(0, 0, w, h);
  update(); // redraw
}

/* Render a scene */
void MyOGLWidget::paintGL() {
  glClear(GL_COLOR_BUFFER_BIT);

  if (!vboVertices) {
    return; // nothing to draw
  }

  /* make program, texture, vao active */
  currentProgram->bind();
  texture->bind();
  vao->bind();

  int sign = mouseButtonDown ? 1 : -1;
  mouseInfo = QVector4D(mouseDragPos.x(), mouseDragPos.y(),
                        sign*mouseClickPos.x(), sign*mouseClickPos.y());
  /* set uniform values in fragment shader */
  currentProgram->setUniformValue("tex0", 0);
  currentProgram->setUniformValue("iResolution", QVector2D(width(), height()));
  currentProgram->setUniformValue("iTime", curTime);
  currentProgram->setUniformValue("iMouse", mouseInfo);

  /* EVENT UNIFORMS */
  currentProgram->setUniformValue("being_fed", m_feed_status);
  currentProgram->setUniformValue("sleeping", m_sleep_status);
  currentProgram->setUniformValue("being_pet", m_pet_status);
  currentProgram->setUniformValue("playing", m_play_status);
  currentProgram->setUniformValue("being_cleaned", m_clean_status);
  currentProgram->setUniformValue("being_disciplined", m_discipline_status);
  currentProgram->setUniformValue("discipline_start_time", m_discipline_start);
  currentProgram->setUniformValue("dead", m_death_status);
  currentProgram->setUniformValue("death_start_time", m_death_start);
  
  /* draw the square that fills the screen */
  glDrawArrays(GL_TRIANGLE_STRIP, 0, numVertices);
  glFlush();

  vao->release();
  currentProgram->release();
  
  if (m_feed_status == 1 && (curTime - m_feed_start >= m_feed_timer)) {
    m_feed_status = 0;
    m_feed_start = 0; 
    currentProgram->setUniformValue("being_fed", m_feed_status);
  }

  if (m_sleep_status == 1 && (curTime - m_sleep_start >= m_sleep_timer)) {
    m_sleep_status = 0;
    m_sleep_start = 0; 
    currentProgram->setUniformValue("sleeping", m_sleep_status);
  }
  
  if (m_pet_status == 1 && (curTime - m_pet_start >= m_pet_timer)) {
    m_pet_status = 0;
    m_pet_start = 0; 
    currentProgram->setUniformValue("being_pet", m_pet_status);
  }

  if (m_play_status == 1 && (curTime - m_play_start >= m_play_timer)) {
    m_play_status = 0;
    m_play_start = 0; 
    currentProgram->setUniformValue("playing", m_play_status);
  }
  
  if (m_clean_status == 1 && (curTime - m_clean_start >= m_clean_timer)) {
    m_clean_status = 0;
    m_clean_start = 0; 
    currentProgram->setUniformValue("being_cleaned", m_clean_status);
  }  

  if (m_discipline_status == 1 && (curTime - m_discipline_start >=
    m_discipline_timer)) {

    m_discipline_status = 0;
    m_discipline_start = 0; 
    currentProgram->setUniformValue("being_disciplined", m_discipline_status);
  }

  if (m_death_status == 1 && (curTime - m_death_start >= m_death_timer)) {
    m_death_status = 0;
    m_death_start = 0;
    
    /* RESET STATS */
    m_pet = 600;
    m_play = 500;
    m_clean = 1250;
    m_hunger = 400;
    m_tired = 1000;
    m_discipline = 1500;

    m_hungerWarn = false;
    m_sleepWarn = false;
    m_petWarn = false;
    m_playWarn = false;
    m_cleanWarn = false;
    m_disciplineWarn = false;
  }

}
void MyOGLWidget::mousePressEvent(QMouseEvent *event){
    float x = event->position().x();
    float y = event->position().y();
    mouseClickPos = QVector2D(x, height() - y);
}

void MyOGLWidget::mouseMoveEvent(QMouseEvent *event){
    float x = event->position().x();
    float y = event->position().y();
    mouseDragPos = QVector2D(x, height() - y);
    mouseButtonDown = (event->buttons() & Qt::LeftButton);
}

void MyOGLWidget::createShaders() {

  destroyShaders(); // get rid of any old shaders

  vertexShader = new QOpenGLShader(QOpenGLShader::Vertex);
  if (!vertexShader->compileSourceFile("shaders/vshader.glsl")) {
    qWarning() << vertexShader->log();
  }

  addShader("shaders/fshader.glsl"); 
  /* TODO: optionally add more shaders here and code to switch shaders */
}

/* STOP: You likely do not need to edit anything below this line  
   You may want to look at the code to see how some features work
   but it is not necessary to understand the methods below to complete
   lab1 */

/* given the name of a fragment shader file, create and add to
   the list of shader programs. */
void MyOGLWidget::addShader(const QString &fshaderFile) {

  QOpenGLShader *fs = new QOpenGLShader(QOpenGLShader::Fragment);
  if (!fs->compileSourceFile(fshaderFile)) {
    qWarning() << fs->log();
    delete fs;
    return;
  }
  fragShaders.append(fs);

  QOpenGLShaderProgram *sp = new QOpenGLShaderProgram();
  sp->addShader(vertexShader); // same vertex shader for all programs
  sp->addShader(fs);

  if (!sp->link()) { // undo badness 
    qWarning() << sp->log() << Qt::endl;
    delete sp; sp = nullptr;
    fragShaders.removeLast();
    delete fs; fs= nullptr;
    return;
  }

  shaderPrograms.append(sp);
  // if no current program, set this as current
  if (!currentProgram) {
    currentProgram = sp;
  }
}

void MyOGLWidget::reloadShaders() {
  destroyShaders();
  createShaders();
  emit updateStatus("Reloaded shaders from disk");
  update(); // redraw and show original image
} 

void MyOGLWidget::createVBOs() {
  destroyVBOs(); // get rid of any old buffers

  /* create VAO first. It will remember VBO and some ShaderProgram ops */
  vao = new QOpenGLVertexArrayObject(this);
  vao->create();
  vao->bind();

  /* Create VBO */
  vboVertices = new QOpenGLBuffer(QOpenGLBuffer::VertexBuffer);
  vboVertices->create();
  vboVertices->bind();

  vboVertices->setUsagePattern(QOpenGLBuffer::StaticDraw);
  /* copy data from CPU to GPU */
  vboVertices->allocate(vertices, numVertices * sizeof(QVector2D));

  currentProgram->bind();
  /* connect variables in currentProgram to data in 'current' VBO */
  currentProgram->enableAttributeArray("vPosition");
  /* vertices are first in buffer */
  currentProgram->setAttributeBuffer("vPosition", GL_FLOAT, 0, 2, 0);

  vao->release(); 
  vboVertices->release();
  currentProgram->release();
  
  /* CPU data not needed at all after this point */
  delete[] vertices;
  vertices = nullptr;
}

/* destructor for entire application window */
MyOGLWidget::~MyOGLWidget() {
  makeCurrent(); // needed for texture cleanup
  destroyVBOs();
  destroyShaders();
  if (texture){
    texture->destroy();
    delete texture; texture = nullptr;
  }
  delete timer; timer = nullptr;
}

/* cleanup on exit */
void MyOGLWidget::destroyShaders() {

  /* one vertex shader */
  delete vertexShader;
  vertexShader = nullptr;

  /* multiple fragment shaders */
  QOpenGLShader *fs;
  while (!fragShaders.isEmpty()) {
    fs = fragShaders.takeLast();
    delete fs;
  };

  /* multiple shader programs */
  while( !shaderPrograms.isEmpty()) {
    currentProgram = shaderPrograms.takeLast();
    currentProgram->release();
    delete currentProgram;
  };
  currentProgram = nullptr;

}

/* cleanup VBOs */
void MyOGLWidget::destroyVBOs() {

  if (vao) {
    vao->release();
    delete vao;
    vao = nullptr;
  }

  if (vboVertices) {
    vboVertices->release();
    delete vboVertices;
    vboVertices = nullptr;
  }

}