#include "DOS.H"
#include "LzmaDec.h"

#define ADDR(p) ((word)(unsigned)(p))

static const struct {
    const char *name;
    unsigned size;
} files[] = {
    {"X:\\FPROT\\F-PROT.EXE", 463315},
    {"X:\\FPROT\\ENGLISH.TX0", 18935},
    {"X:\\FPROT\\MACRO.DEF", 547675},
    {"X:\\FPROT\\SIGN.DEF", 1163309},
    {"X:\\FPROT\\SIGN2.DEF", 5688715}
};

static Byte dictionary[16384], input[8192];
static CLzmaProb probs[8192];
static CLzmaDec decoder;

static void *allocate(ISzAllocPtr allocator, size_t bytes)
{
    (void)allocator;
    return bytes <= sizeof probs ? probs : NULL;
}

static void release(ISzAllocPtr allocator, void *ptr)
{
    (void)allocator;
    (void)ptr;
}

static int prompt(const char *name, int cancel)
{
    dos(0x0c00, 0, 0, 0); // Discard keys left over from the previous menu.
    print("Insert $");
    print(name);
    print(cancel ? " in A: (Enter, Esc cancels) $": " in A: and press Enter $");
    word key;
    do {
        __asm__ volatile ("int $0x16" : "=a"(key) : "a"((word)0) : "cc");
    } while ((key & 255) != 13 && !(cancel && (key & 255) == 27));
    print("\r\n$");
    return (key & 255) == 13;
}

static int open_part(int n)
{
    static char name[] = "A:\\PART1.LZM";
    static char label[] = "DATA1$";
    name[7] = label[4] = '0' + n;
    while (prompt(label, 1)) {
        dos(0x0d00, 0, 0, 0);
        int fd = dos(0x3d00, 0, 0, ADDR(name));
        if (fd >= 0) return fd;
        print("Wrong disk or unreadable file. $");
    }
    return -1;
}

static int unpack(void)
{
    int part = 0, fd = -1;
    SizeT pos = 0, end = 0;
    ELzmaStatus status = LZMA_STATUS_NOT_SPECIFIED;
    for (unsigned i = 0; i < sizeof files / sizeof files[0]; i++) {
        int out = dos(0x5b00, 0, 0, ADDR(files[i].name)); // Create new only.
        if (out < 0) return 0;
        unsigned left = files[i].size;
        while (left) {
            if (pos == end) {
                if (fd < 0) {
                    if (++part > 3 || (fd = open_part(part)) < 0) return 0;
                }
                int bytes = dos(0x3f00, fd, sizeof input, ADDR(input));
                if (bytes < 0) return 0;
                if (!bytes) {
                    dos(0x3e00, fd, 0, 0);
                    fd = -1;
                    continue;
                }
                pos = 0;
                end = bytes;
            }
            if (decoder.dicPos == sizeof dictionary) decoder.dicPos = 0;
            SizeT start = decoder.dicPos, limit = sizeof dictionary;
            if (left < limit - start) limit = start + left;
            SizeT used = end - pos;
            if (LzmaDec_DecodeToDic(&decoder, limit, input + pos, &used,
                                    LZMA_FINISH_ANY, &status) != SZ_OK) return 0;
            pos += used;
            int count = decoder.dicPos - start;
            if (!used && !count) return 0;
            if (count && dos(0x4000, out, count, ADDR(dictionary + start)) != count)
                return 0;
            left -= count;
        }
        if (dos(0x3e00, out, 0, 0) < 0) return 0;
    }
    return part == 3;
}

static int label_ok(const unsigned char *label)
{
    const char expected[] = "HALLELU-.JAH";
    for (int i = 0; i < 12; i++)
        if ((label[i] & 0xdf) != (expected[i] & 0xdf)) return 0;
    return 1;
}

void _start(void)
{
    unsigned char args;
    __asm__ volatile ("movb 0x80,%0" : "=r"(args));
    if (args) {
        if (dos(0x4409, 24, 0, 0) < 0) finish(0);
        print("X: already assigned. RAM disk skipped.\r\n$");
        finish(1);
    }
    // RDISK sets this volume label. Never write to an arbitrary X: drive.
    static unsigned char dta[43];
    dos(0x1a00, 0, 0, ADDR(dta));
    if (dos(0x4e00, 0, 8, ADDR("X:\\*.*")) < 0 || dta[21] != 8 ||
        !label_ok(dta + 30)) {
        print("Cannot verify RAM disk X:.\r\n$");
        finish(1);
    }
    static const ISzAlloc allocator = {allocate, release};
    static const Byte properties[] = {0x5d, 0, 64, 0, 0};
    LzmaDec_Construct(&decoder);
    if (LzmaDec_AllocateProbs(&decoder, properties, 5, &allocator) != SZ_OK)
        finish(1);
    decoder.dic = dictionary;
    decoder.dicBufSize = sizeof dictionary;
    LzmaDec_Init(&decoder);
    if (dos(0x3900, 0, 0, ADDR("X:\\FPROT")) < 0) finish(1);
    int ok = unpack();
    do {
        prompt("BASE$", 0);
        dos(0x0d00, 0, 0, 0);
    } while (dos(0x4300, 0, 0, ADDR("A:\\CHECK.COM")) < 0);
    finish(!ok);
}
