// Call the unchanged upstream doctest engine, compiled without instrumentation.
int ltest_doctest_main(int argc, char** argv);

int main(int argc, char** argv) { return ltest_doctest_main(argc, argv); }
