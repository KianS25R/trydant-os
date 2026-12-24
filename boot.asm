; sub mov rel test lea xor call extern add idiv imul section jmp ret cqo sar movsd mulsd divsd dec addsd subsd cvtsd2si cvtsi2sd
; rax rcx rdx r8 r9 rsp eax ecx edx ax al ah di sp si
; resb resq db dd dq dword qword global text bss data
; jg jmp if > je jmp if == jne jmp if not == jge jmp if >= jb jmp if < jbe jmp if <=

[bits 16]
[org 0x7C00]

section .bss
	buffer: resb 64
	name: resb 64

section .text
global main

main:
	xor ax, ax
	mov ds, ax
	mov es, ax
	mov ss, ax
	mov sp, 0x7C00
	mov [boot_drive], dl 
	cld
	call clrscreen
	mov bl, 0x1F
	mov si, msg
	call print
	mov ah, 0x02
	mov al, 4
	mov ch, 0
	mov cl, 2
	mov dh, 0
	mov dl, [boot_drive]
	mov bx, 0x8000
	int 0x13
	jc error
	jmp 0x0000:0x8000

hang:
	hlt
	jmp hang

clrscreen:
	mov ax, 0x0600
	mov bh, 0x1F
	xor cx, cx
	mov dx, 0x184F
	int 0x10
	mov ah, 0x02
	mov bh, 0x00
	mov dh, 0x05
	mov dl, 0x0A
	xor dx, dx
	int 0x10
	ret

newline:
	inc dh
	mov dl, 0x00
	mov ah, 0x02
	int 0x10
	ret

input:
	call print
	mov di, buffer
	mov byte [di], 0
	.type:
		mov ah, 0x00
		int 0x16
		mov [kb], al
		mov si, kb
		cmp al, 0x0d
		je .done
		mov [di], al
		inc di
		call print
		jmp .type
	.done:
		call newline
		mov si, buffer
		call print
		call newline
		ret

clrbuf:
	mov di, buffer
	mov cx, 64
	cld
	rep stosb
	mov di, buffer
	ret

print:
	xor cx, 0x05
	.ploop:
		lodsb
		test al, al
		jz .done
		mov ah, 0x09
		mov cx, 0x0001
		int 0x10
		inc dl
		mov ah, 0x02
		int 0x10
		jmp .ploop
	.done:
		ret

error:
	mov si, em
	call print
	jmp $
	


msg db "Booting into trydant OS", 0
em db "Error failed to boot into trydant OS", 0
kb db 0, 0
boot_drive db 0

times 510 - ($ - $$) db 0
dw 0xAA55