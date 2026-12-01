// Call the unchanged upstream Catch2 engine, compiled without instrumentation.
int ltest_libcoro_main(int argc, char** argv);

int main(int argc, char** argv) { return ltest_libcoro_main(argc, argv); }
