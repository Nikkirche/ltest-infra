#define BOOST_TEST_MODULE LTestGeometryPoints
// clang-format off
#include <boost/test/unit_test.hpp>
#include <test/geometries/point_xy.cpp>
// clang-format on
BOOST_AUTO_TEST_CASE(original_point_xy) {
  BOOST_REQUIRE_EQUAL(test_main(0, nullptr), 0);
}
