// The upstream runner and registry are compiled natively with main renamed.
int ltest_acutest_main(int, char**);

int main(int argc, char** argv) { return ltest_acutest_main(argc, argv); }
