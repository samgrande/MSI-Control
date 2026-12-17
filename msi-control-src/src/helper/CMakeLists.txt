cmake_minimum_required(VERSION 3.25)

project(MSIControlHelper LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_POSITION_INDEPENDENT_CODE ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS
  Core
  DBus
)

add_executable(msi-control-helper
  helper.h
  helper.cpp
  readwrite.h
  readwrite.cpp
  msi-ec.h
  msi-ec.cpp
)
target_link_libraries(msi-control-helper PRIVATE
  Qt6::Core
  Qt6::DBus
)
