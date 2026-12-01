int ltest_beast_main(int, const char **);

int main(int argc, char **argv) {
  return ltest_beast_main(argc, const_cast<const char **>(argv));
}
