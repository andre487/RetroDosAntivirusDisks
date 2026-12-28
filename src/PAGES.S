.intel_syntax noprefix
.code16
.global _start
_start:
    xor di,di
    mov si,offset rows
draw:
    lea dx,[si+2]
    mov ah,9
    int 0x21
wait_key:
    xor ah,ah
    int 0x16
    cmp al,27
    jne enter
    mov di,128
    jmp done
enter:
    cmp al,13
    je done
    cmp ah,0x48
    je up
    cmp ah,0x50
    jne wait_key
    add si,64
    cmp si,offset endrows
    jb draw
    jmp _start
up:
    cmp si,offset rows
    jne prev
    mov si,offset endrows
prev:
    sub si,64
    jmp draw
done:
    mov dx,offset newline
    mov ah,9
    int 0x21
    mov bx,[si]
    mov ax,0x38ff
    mov dx,0xffff
    int 0x21
    jc failed
    mov ax,si
    sub ax,offset rows
    mov cl,6
    shr ax,cl
    inc ax
    add ax,di
    mov ah,0x4c
    int 0x21
failed:
    mov ax,0x4cff
    int 0x21
newline: .ascii "\r\n$"
rows:
.include "ROWS.INC"
endrows:
.if (endrows-rows) % 64
.error "Invalid menu row size"
.endif
