# files: a directory over HTTP (wai-app-static)

**What it means.** A site is a function from paths (wai's pieces) to what is
there: a file (bytes, kind, size, time), a directory, or nothing. A request
means, for GET and HEAD only (405 otherwise): a piece starting with "." is
nothing; a file is 200 with its media type (by its name's end, as mime-types
has it), Last-Modified and Accept-Ranges; 304 when If-Modified-Since is that
time; 206 for one byte range; a directory named with "/" is its index.html
(or index.htm), or else its listing; without the "/" a 302 to the path with
it; else 404 "File not found".

A listing (wai-app-static's defaultListing) means an HTML table of what the
directory holds but its hidden names: folders first (".." the first of them,
below the top), then files, each group by name; a file's time as
"%d-%b-%Y %X" in UTC and its size in B, KB, MB or GB (a step each past
1024, whole units, commas every three digits); rows alternating; names
escaped as blaze-html escapes them.

**Outside Bend**: `effs/files.c`, two calls Base lacks: stat(2)
(`fs.stat.raw`: kind, size, time) and readdir(3) (`fs.ls.raw`: a
directory's names, sorted bytewise).

**Checked** against the Haskell backend by `server/test/compare.sh` (same
status, type, Location and bytes): the site's files, and six listings
(the site's `/bend/`; a directory of the bed's with folders, hidden names,
a name with `& < > " '`, sizes of 0, 1024, 1025 and 2100000 bytes, an
empty folder, a name with a space).
