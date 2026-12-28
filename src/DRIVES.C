#include "DOS.H"

void _start(void)
{
    static char label[] = "A: $";
    for (int drive = 1; drive <= 26; drive++) {
        // Query assignment without reading removable media.
        if (dos(0x4409, drive, 0, 0) >= 0) {
            label[0] = 'A' + drive - 1;
            print(label);
        }
    }
    print("\r\n$");
    finish(0);
}
