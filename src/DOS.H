// DOS .COM programs share one segment for code, data and stack.
typedef unsigned short word;

static inline int dos(word ax, word bx, word cx, word dx)
{
    unsigned char failed;
    __asm__ volatile ("int $0x21"
                      : "+a"(ax), "+b"(bx), "+c"(cx), "+d"(dx), "=@ccc"(failed)
                      : : "memory");
    return failed ? -1 : ax;
}

static inline void print(const char *message)
{
    dos(0x0900, 0, 0, (word)(unsigned)message);
}

static inline void finish(unsigned char status)
{
    dos(0x4c00 | status, 0, 0, 0);
    __builtin_unreachable();
}
