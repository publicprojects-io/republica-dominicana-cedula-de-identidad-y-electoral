// A second translation unit that includes the header. The test program links it with
// test_republica_dominicana_cedula_de_identidad_y_electoral.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/republica_dominicana_cedula_de_identidad_y_electoral.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::republica_dominicana_cedula_de_identidad_y_electoral::is_valid(value);
}
