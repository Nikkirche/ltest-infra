// Debian 12 provides errc in libbsd.so.0, but the worker lacks libbsd-dev.
_Noreturn void errc(int status, int code, const char *format, ...);
