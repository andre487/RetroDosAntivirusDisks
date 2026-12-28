#include "DOS.H"

#if defined(CHECKC)
#define ROOT "C:\\FPROT\\"
#elif defined(CHECKALT)
#define ROOT "\\F-PROT\\"
#else
#define ROOT "\\FPROT\\"
#endif

static int verify(const char *path, unsigned expected)
{
    static unsigned char buffer[8192];
    int handle = dos(0x3d00, 0, 0, (word)(unsigned)path);
    if (handle < 0)
        return 0;

    unsigned crc = ~0u;
    int size;
    while ((size = dos(0x3f00, handle, sizeof buffer, (word)(unsigned)buffer)) > 0) {
        for (int i = 0; i < size; i++) {
            crc ^= buffer[i];
            for (int bit = 0; bit < 8; bit++)
                crc = (crc >> 1) ^ ((crc & 1) ? 0xedb88320u : 0);
        }
    }
    return dos(0x3e00, handle, 0, 0) >= 0 && size == 0 && ~crc == expected;
}

void _start(void)
{
    unsigned char drive;
    // Function 19h returns AL only and does not define the carry flag.
    __asm__ volatile ("int $0x21" : "=a"(drive) : "a"((word)0x1900) : "cc");
#ifdef CHECKC
    if (drive != 0) finish(1);
#else
    if (drive < 3) finish(1);
#endif
    finish(!(verify(ROOT "F-PROT.EXE", 0xb16b4c0a) &&
             verify(ROOT "SIGN.DEF", 0x940a8dfd) &&
             verify(ROOT "SIGN2.DEF", 0x06fdf073) &&
             verify(ROOT "MACRO.DEF", 0xfa39183c) &&
             verify(ROOT "ENGLISH.TX0", 0x42e8c464)));
}
