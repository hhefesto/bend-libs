# entropy: random bytes (entropy)

`en.bytes(n)`: n bytes read from /dev/urandom (getrandom(2)'s source, never
blocking once seeded). IO only: what it means is what the kernel promises.
