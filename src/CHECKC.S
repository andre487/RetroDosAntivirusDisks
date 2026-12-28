.intel_syntax noprefix
.code16
.global _start
_start:
mov ah,0x19
int 0x21
cmp al,0
jne fail
mov dx,offset FPROTEXE
call verify
cmp edi,0xb16b4c0a
jne fail
jmp endFPROTEXE
FPROTEXE: .asciz "C:\\FPROT\\F-PROT.EXE"
endFPROTEXE:
mov dx,offset SIGNDEF
call verify
cmp edi,0x940a8dfd
jne fail
jmp endSIGNDEF
SIGNDEF: .asciz "C:\\FPROT\\SIGN.DEF"
endSIGNDEF:
mov dx,offset SIGN2DEF
call verify
cmp edi,0x06fdf073
jne fail
jmp endSIGN2DEF
SIGN2DEF: .asciz "C:\\FPROT\\SIGN2.DEF"
endSIGN2DEF:
mov dx,offset MACRODEF
call verify
cmp edi,0xfa39183c
jne fail
jmp endMACRODEF
MACRODEF: .asciz "C:\\FPROT\\MACRO.DEF"
endMACRODEF:
mov dx,offset ENGLISHTX0
call verify
cmp edi,0x42e8c464
jne fail
jmp endENGLISHTX0
ENGLISHTX0: .asciz "C:\\FPROT\\ENGLISH.TX0"
endENGLISHTX0:

mov ax,0x4c00
int 0x21
fail:
mov ax,0x4c01
int 0x21
verify:
mov ax,0x3d00
int 0x21
jc fail
mov bx,ax
mov edi,-1
readblock:
mov ah,0x3f
mov cx,8192
mov dx,0x2000
int 0x21
jc fail
or ax,ax
jz done
mov cx,ax
mov si,0x2000
next:
lodsb
movzx eax,al
xor edi,eax
mov dl,8
bit:
shr edi,1
jnc skip
xor edi,0xedb88320
skip:
dec dl
jnz bit
loop next
jmp readblock
done:
mov ah,0x3e
int 0x21
not edi
ret
