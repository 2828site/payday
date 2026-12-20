cmake_minimum_required(VERSION 3.21)
project(payday LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

find_package(Qt6 REQUIRED COMPONENTS Core Gui Network Qml Quick QuickControls2 DBus Test)

# Everything but main.cpp, shared by the app and the tests, so each source
# compiles once and a new file in src/ needs no line here.
file(GLOB payday_sources CONFIGURE_DEPENDS src/*.cpp src/*.h)
list(REMOVE_ITEM payday_sources ${CMAKE_SOURCE_DIR}/src/main.cpp)
add_library(payday_core STATIC ${payday_sources})
target_include_directories(payday_core PUBLIC src)
target_link_libraries(payday_core PUBLIC
  Qt6::Core Qt6::Gui Qt6::Network Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::DBus)
target_compile_options(payday_core PUBLIC -Wall -Wextra)

add_executable(payday src/main.cpp src/resources.qrc)
target_link_libraries(payday PRIVATE payday_core)

# The tests load the real Main.qml, so they carry the resources too.
enable_testing()
add_executable(payday_tests tests/payday_tests.cpp src/resources.qrc)
target_link_libraries(payday_tests PRIVATE payday_core Qt6::Test)
add_test(NAME payday_tests COMMAND payday_tests)
set_tests_properties(payday_tests PROPERTIES ENVIRONMENT QT_QPA_PLATFORM=offscreen)

# `cmake --install build --prefix ~/.local` puts the app in the launcher
# before it is packaged; a package installs the same files under /usr.
include(GNUInstallDirs)
install(TARGETS payday RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES share/payday.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES share/payday.svg DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
install(FILES LICENSE NOTICE DESTINATION ${CMAKE_INSTALL_DATADIR}/licenses/payday)
