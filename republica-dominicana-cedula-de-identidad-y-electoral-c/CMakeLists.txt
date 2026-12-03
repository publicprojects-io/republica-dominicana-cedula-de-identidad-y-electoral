# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(republica_dominicana_cedula_de_identidad_y_electoral LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(republica_dominicana_cedula_de_identidad_y_electoral STATIC src/republica_dominicana_cedula_de_identidad_y_electoral.c)
target_include_directories(republica_dominicana_cedula_de_identidad_y_electoral PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(republica_dominicana_cedula_de_identidad_y_electoral PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_republica_dominicana_cedula_de_identidad_y_electoral tests/test_republica_dominicana_cedula_de_identidad_y_electoral.c)
  target_link_libraries(test_republica_dominicana_cedula_de_identidad_y_electoral PRIVATE republica_dominicana_cedula_de_identidad_y_electoral)
  if(NOT MSVC)
    target_compile_options(test_republica_dominicana_cedula_de_identidad_y_electoral PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_republica_dominicana_cedula_de_identidad_y_electoral COMMAND test_republica_dominicana_cedula_de_identidad_y_electoral)
endif()
