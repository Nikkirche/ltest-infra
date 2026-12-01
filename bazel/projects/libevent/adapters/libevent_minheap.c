#include <event2/event.h>
#include <tinytest.h>
#include <util-internal.h>

extern struct testcase_t minheap_testcases[];
struct evutil_weakrand_state test_weakrand_state;
static struct testgroup_t groups[] = {{"minheap/", minheap_testcases},
                                      END_OF_GROUPS};
int main(int argc, const char **argv) {
  evutil_weakrand_seed_(&test_weakrand_state, 0);
  return tinytest_main(argc, argv, groups);
}
