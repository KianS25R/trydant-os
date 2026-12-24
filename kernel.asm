; location to print 32b 0xB8000 + (row × 0x50 + column) × 2 for edi

[bits 16]
[org 0x8000]

section .bss
	buffer: resb 64

section .text

cld
call clrscreen
mov bl, 0x1F
mov si, welcome
call print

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
		mov byte [di], 0
		call print
		jmp .type
	.done:
		mov si, buffer
		ret
strcmp:
	.next:
		mov al, [si]
		cmp al, [di]
		jne .done
		test al, al
		je  .done
		inc si
		inc di
		jmp .next
	.done:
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

welcome db "Welcome to trydant OS", 0
kb db 0, 0

mode db "what mode do you want to enter? (32/64): ",0
times 2048-($-$$) db 0