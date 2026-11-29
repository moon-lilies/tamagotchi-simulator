cmake_minimum_required(VERSION 3.20)
project(CS40lab01 LANGUAGES CXX C)

find_package(OpenGL REQUIRED)
FIND_PACKAGE(Qt6 REQUIRED COMPONENTS OpenGLWidgets) #for window UI

#get symlink_data macro, compile info target, default build type
include(${CMAKE_SOURCE_DIR}/cmake_modules/helpers.cmake)

#default parameters that almost every program will need
target_link_libraries(compile_info INTERFACE 
	Qt6::OpenGLWidgets Qt6::Widgets OpenGL::GL)


set(PROGNAME raymarch)
add_executable(${PROGNAME} main.cpp)

#If you add extra source files, append them to the list below
target_sources(${PROGNAME} PRIVATE
  mainwindow.h
  mainwindow.cpp
  mainwindow.ui
  myoglwidget.h
  myoglwidget.cpp
)

#usual CS40 lab boilerplate for Qt projects
set_target_properties(${PROGNAME} PROPERTIES
  AUTOMOC ON
  AUTOMOC_MOC_OPTIONS -p${CMAKE_CURRENT_LIST_DIR}
  AUTOUIC ON
)
target_include_directories(${PROGNAME} PRIVATE ${CMAKE_CURRENT_LIST_DIR})
target_link_libraries(${PROGNAME} compile_info)
symlink_data(${PROGNAME}_data data)
symlink_data(${PROGNAME}_shaders shaders)