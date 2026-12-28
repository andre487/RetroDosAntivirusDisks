#include "DOS.H"

static const struct {
    word country;
    char label[76];
} pages[] = {
#include "ROWS.INC"
};

void _start(void)
{
    const unsigned count = sizeof pages / sizeof pages[0];
    unsigned index = 0;
    word key;
    print("     Code page   Character set                     Keyboard\r\n\r\n"
          "For Russian Windows 95/98 choose option 1 (CP866).$");
    // Return to the selection row even if printing the hint scrolled the screen.
    __asm__ volatile ("mov $3, %%ah; int $0x10; dec %%dh; xor %%dl, %%dl;"
                      "mov $2, %%ah; int $0x10"
                      : : "b"((word)0) : "ax", "cx", "dx", "cc");
    for (;;) {
        print(pages[index].label);
        __asm__ volatile ("int $0x16" : "=a"(key) : "a"((word)0) : "cc");
        if ((key & 255) == 13 || (key & 255) == 27)
            break;
        if ((key >> 8) == 0x48)
            index = index ? index - 1 : count - 1;
        if ((key >> 8) == 0x50)
            index = index + 1 == count ? 0 : index + 1;
    }
    print("\r\n\r\n$");
    if (dos(0x38ff, pages[index].country, 0, 0xffff) < 0)
        finish(255);
    // PAGES.BAT uses the high bit to skip DOSLFN on Esc.
    finish(index + 1 + ((key & 255) == 27 ? 128 : 0));
}
