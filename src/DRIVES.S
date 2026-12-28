.intel_syntax noprefix
.code16
.global _start
_start:
    mov bl,1
next:
    # IOCTL checks the assigned drive without reading removable media.
    mov ax,0x4409
    int 0x21
    jc skip
    mov al,bl
    add al,'A'-1
    mov [letter],al
    mov dx,offset letter
    mov ah,9
    int 0x21
skip:
    inc bl
    cmp bl,26
    jbe next
    mov dx,offset newline
    mov ah,9
    int 0x21
    mov ax,0x4c00
    int 0x21
letter: .ascii "A: $"
newline: .ascii "\r\n$"
