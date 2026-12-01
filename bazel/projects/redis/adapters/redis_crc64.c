#include <stdio.h>
int crc64Test(int argc, char **argv, int flags);
int main(void) {
  char *args[] = {"redis-server", "test", "crc64", "custom", 0};
  int result = crc64Test(4, args, 0);
  if (!result) puts("Completed original Redis CRC64 correctness mode");
  return result;
}
