cmake_minimum_required(VERSION 3.16)

project(republica_dominicana_cedula_de_identidad_y_electoral
  VERSION 0.1.1
  DESCRIPTION "Validate the Identity and Electoral Card of Dominican Republic"
  HOMEPAGE_URL "https://github.com/publicprojects-io/republica-dominicana-cedula-de-identidad-y-electoral/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::republica_dominicana_cedula_de_identidad_y_electoral to get the include path and C++17.
add_library(republica_dominicana_cedula_de_identidad_y_electoral INTERFACE)
add_library(publicprojects::republica_dominicana_cedula_de_identidad_y_electoral ALIAS republica_dominicana_cedula_de_identidad_y_electoral)
target_include_directories(republica_dominicana_cedula_de_identidad_y_electoral INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(republica_dominicana_cedula_de_identidad_y_electoral INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(republica_dominicana_cedula_de_identidad_y_electoral CONFIG REQUIRED) provides publicprojects::republica_dominicana_cedula_de_identidad_y_electoral.
install(TARGETS republica_dominicana_cedula_de_identidad_y_electoral EXPORT republica_dominicana_cedula_de_identidad_y_electoral-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT republica_dominicana_cedula_de_identidad_y_electoral-targets
  FILE republica_dominicana_cedula_de_identidad_y_electoralConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/republica_dominicana_cedula_de_identidad_y_electoral)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_republica_dominicana_cedula_de_identidad_y_electoral tests/test_republica_dominicana_cedula_de_identidad_y_electoral.cpp tests/second_unit.cpp)
    target_link_libraries(test_republica_dominicana_cedula_de_identidad_y_electoral PRIVATE publicprojects::republica_dominicana_cedula_de_identidad_y_electoral)
    set_target_properties(test_republica_dominicana_cedula_de_identidad_y_electoral PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_republica_dominicana_cedula_de_identidad_y_electoral PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_republica_dominicana_cedula_de_identidad_y_electoral PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_republica_dominicana_cedula_de_identidad_y_electoral COMMAND test_republica_dominicana_cedula_de_identidad_y_electoral)
  endif()
endif()
