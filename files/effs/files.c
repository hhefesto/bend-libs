// files' system call
// ===================
//
// fs.stat.raw(path) means what stat(2) says of a path (following links): its
// kind (0 nothing there, 1 a file, 2 a directory, 3 something else), its
// size in bytes, and when it last changed (seconds since 1970 and the
// nanoseconds after them).

#include <errno.h>
#include <string.h>
#include <sys/stat.h>

#ifdef CID(fs.stat.raw)
Term fs_stat_run(Env e, Term* f, IoWork* w) {
  u64         n    = 0;
  char*       path = io_cstr(e, f[0], &n);
  int         bad  = io_nul(path, n);
  struct stat st;
  u32         k    = 0;
  u64         size = 0, secs = 0, ns = 0;
  if (!bad && stat(path, &st) == 0) {
    k    = S_ISREG(st.st_mode) ? 1 : S_ISDIR(st.st_mode) ? 2 : 3;
    size = (u64)st.st_size;
    secs = (u64)st.st_mtim.tv_sec;
    ns   = (u64)st.st_mtim.tv_nsec;
  }
  free(path);
  return io_tup(e, (Term)k, io_tup(e, (Term)size, io_tup(e, (Term)secs, (Term)ns)));
}

static void __attribute__((constructor)) fs_stat_use(void) {
  io_eff(CID(fs.stat.raw), fs_stat_run);
}
#endif
