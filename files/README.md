# files: a directory over HTTP (wai-app-static)

**What it means.** A site is a function from paths (wai's pieces) to what is
there: a file (bytes, kind, size, time), a directory, or nothing. A request
means, for GET and HEAD only (405 otherwise): a piece starting with "." is
nothing; a file is 200 with its media type (by its name's end, as mime-types
has it), Last-Modified and Accept-Ranges; 304 when If-Modified-Since is that
time; 206 for one byte range; a directory named with "/" is its index.html,
without it a 302 to the path with "/"; else 404 "File not found".

**Outside Bend**: `effs/files.c`, stat(2) (`fs.stat.raw`: kind, size, time),
which Base lacks.

Checked against the Haskell backend by `server/test/compare.sh` (the site's
files: same status, type, Location and bytes). Not yet as wai-app-static: a
directory without index.html (it lists it), a hidden piece (403).
