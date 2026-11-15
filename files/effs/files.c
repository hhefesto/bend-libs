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

// fs.ls.raw(path) means the names in a directory, but "." and "..", in
// bytewise order (readdir(3) gives them in none); a directory that does not
// open fails with errno. (Base has no readdir.)
#include <dirent.h>
#include <stdlib.h>

#ifdef CID(fs.ls.raw)
static int fs_ls_cmp(const void* a, const void* b) {
  return strcmp(*(char* const*)a, *(char* const*)b);
}

Term fs_ls_run(Env e, Term* f, IoWork* w) {
  u64   n    = 0;
  char* path = io_cstr(e, f[0], &n);
  DIR*  d    = io_nul(path, n) ? NULL : opendir(path);
  int   code = io_nul(path, n) ? EILSEQ : errno;
  free(path);
  if (d == NULL) {
    return io_fail(e, (u32)code, NULL);
  }
  u64    len = 0, cap = 64;
  char** xs  = io_mem(malloc(cap * sizeof(char*)));
  struct dirent* de;
  while ((de = readdir(d)) != NULL) {
    if (strcmp(de->d_name, ".") == 0 || strcmp(de->d_name, "..") == 0) {
      continue;
    }
    if (len == cap) {
      cap *= 2;
      xs = io_mem(realloc(xs, cap * sizeof(char*)));
    }
    xs[len++] = io_mem(strdup(de->d_name));
  }
  closedir(d);
  qsort(xs, len, sizeof(char*), fs_ls_cmp);
  Term list = term_pak(CID(Nil), 0);
  for (u64 i = len; i > 0; i -= 1) {
    list = io_node(e, CID(Con), io_str(e, xs[i - 1], strlen(xs[i - 1])), list);
    free(xs[i - 1]);
  }
  free(xs);
  return io_done(e, list);
}

static void __attribute__((constructor)) fs_ls_use(void) {
  io_eff(CID(fs.ls.raw), fs_ls_run);
}
#endif
