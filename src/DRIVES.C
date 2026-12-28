#include "DOS.H"

#define ADDR(p) ((word)(unsigned)(p))

// Return Fail on an empty drive. DOS restores INT 24h on program exit.
__attribute__((naked)) static void fail(void)
{
    __asm__("mov $3, %al; iretw");
}

static unsigned capacity(int drive)
{
    static char root[] = "A:\\";
    static struct {
        word size, version;
        unsigned sectors, bytes, available, clusters, rest[6];
    } space;
    root[0] = 'A' + drive - 1;
    space.size = 0;
    word ax = 0x7303, cx = sizeof space, dx = ADDR(root), bx;
    unsigned char error;
    __asm__ volatile ("int $0x21" : "+a"(ax), "+c"(cx), "+d"(dx), "=@ccc"(error)
                      : "D"(ADDR(&space)) : "memory");
    if (!error && space.size >= 20)
        return ((unsigned long long)space.clusters * space.sectors * space.bytes) >> 10;

    // Legacy block devices and CD-ROM redirectors may only implement AH=36h.
    ax = 0x3600;
    dx = drive;
    __asm__ volatile ("int $0x21" : "+a"(ax), "=b"(bx), "=c"(cx), "+d"(dx)
                      : : "cc", "memory");
    if (ax == 0xffff) return 0;
    return ((unsigned long long)ax * cx * dx) >> 10;
}

static int label(int drive)
{
    static unsigned char dta[43];
    static char pattern[] = "A:\\*.*";
    pattern[0] = 'A' + drive - 1;
    dos(0x1a00, 0, 0, ADDR(dta));
    char field[] = "             ";
    int n = 0;
    // Windows can also set the archive bit on a volume label.
    if (dos(0x4e00, 0, 8, ADDR(pattern)) >= 0 && (dta[21] & ~0x20) == 8) {
        // FindFirst formats a volume label as 8.3 and trims padding before the dot.
        for (int i = 0; i < 12 && dta[30+i]; i++) {
            if (dta[30+i] == '.') n = 8;
            else if (n < 11) field[n++] = dta[30+i];
        }
    }
    int fallback = !n;
    if (fallback) {
        // DOS media ID includes the 11-byte label from the volume boot record.
        static struct {
            word level;
            unsigned char serial[4];
            char label[11], type[8];
        } id;
        id.level = 0;
        if (dos(0x6900, drive, 0, ADDR(&id)) >= 0) {
            const char empty[] = "NO NAME    ";
            int i = 0;
            while (i < 11 && id.label[i] == empty[i]) i++;
            if (i < 11)
                for (; n < 11 && id.label[n]; n++) field[n] = id.label[n];
        }
    }
    while (n && field[n-1] == ' ') n--;
    if (!n) field[0] = '-';
    else if (fallback) field[n] = '*';
    dos(0x4000, 1, sizeof field - 1, ADDR(field));
    return fallback && n;
}

void _start(void)
{
    dos(0x2524, 0, 0, ADDR(fail));
    int hasFallback = 0;
    print("Drive  Label           Capacity\r\n$");
    for (int drive = 1; drive <= 26; drive++) {
        if (dos(0x4409, drive, 0, 0) < 0) continue;
        static char prefix[] = "A:     $";
        prefix[0] = 'A' + drive - 1;
        print(prefix);
        if (drive <= 2) {
            int active = dos(0x440e, drive, 0, 0) & 255;
            if (active > 0 && active <= 2 && active != drive) {
                print("Floppy alias\r\n$");
                continue;
            }
        }
        unsigned size = capacity(drive);
        if (!size) {
            print("Not ready\r\n$");
            continue;
        }
        hasFallback |= label(drive);
        int mib = size >= 10240;
        if (mib) size >>= 10;
        char digits[] = "          $";
        int i = 10;
        do {
            digits[--i] = '0' + size % 10;
            size /= 10;
        } while (size);
        print(digits);
        print(mib ? " MiB\r\n$" : " KiB\r\n$");
    }
    if (hasFallback) print("* Boot sector label only. It may be outdated.\r\n$");
    finish(0);
}
