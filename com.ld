OUTPUT_FORMAT(binary)
SECTIONS {
    . = 0x100;
    .text : { *(.text._start) *(.text*) *(.rodata*) *(.data*) }
    .bss : { *(.bss*) }
    ASSERT(. < 0xf000, "Insufficient stack space")
    /DISCARD/ : { *(.note*) *(.comment*) }
}
