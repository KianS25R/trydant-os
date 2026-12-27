; location to print 32b 0xB8000 + (row × 0x50 + column) × 2 for edi

[bits 16]
[org 0x8000]

section .bss
	buffer: resb 64
	dest: resb 64
	name: resb 64

section .text

cld
call clrscreen
mov bl, 0x1F
mov si, welcome
call print
call newline 
mov si, askname
call input
mov bp, si
mov si, hname
mov di, dest
call newline
call strcat
mov si, dest
call clrscreen
call print
call newline
call newline
mov si, pkey
call input
call egraphics
mov si, 0x64
mov bx, 0xA0
mov cl, 0x4
call drawpix
mov si, 0x64
mov bx, 0xA0
mov cx, 0x44
mov dl, 0x4
call drawhline
mov si, 0x20
mov bx, 0xA0
mov cx, 0x44
mov dl, 0x4
call drawvline

L1:
	cmp bx, 0xE3
	je Done
	add bx, 0x01
	call drawvline
	jmp L1
	
Done:

call gkey
cmp al, 0x77
jne Done
call clrscreen

hang:
	hlt
	jmp hang

%include "graphics.asm"
%include "keybinds.asm"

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
		cmp al, 0x08
		je .bs
		mov [di], al
		inc di
		mov byte [di], 0
		call print
		jmp .type
	.done:
		mov si, buffer
		ret
	.bs: ; to be implemented later
		jmp .type

strcmp: ; si string to compare to di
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

strcpy: ; copies su to di
	.loop:
		mov al, [si]
		test al, al
		jz .done
		mov [di], al
		inc si
		inc di
		jmp .loop
	.done:
		ret
		
strlen:
	mov ax, 0
	.loop:
		mov al, [si]
		test al, al
		jz .done
		add ax, 1
		inc si
		jmp .loop
	.done:
		ret

strcat: ; concats bp to si and sends it to the adress in di
	.first:
		mov al, [si]
		test al, al
		jz .next
		mov [di], al
		inc si
		inc di
		jmp .first
	.next:
		mov al, [bp]
		test al, al
		jz .done
		mov [di], al
		inc bp
		inc di
		jmp .next
	.done:
		mov [di], al 
		ret


print: ; prints si with style of bl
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

pow:
	mov ax, 1
	mov cx, 0
	.loop:
		cmp cx, di
		je .done
		mul si
		add cx, 1
		jmp .loop
	.done:
		ret

fact:
	mov ax, 1
	mov cx, si
	.loop:
		cmp cx, 1
		je .done
		mul cx
		dec cx
		jmp .loop
	.done:
		ret

welcome db "Welcome to trydant OS", 0
askname db "what is your name?: ", 0
hname db "Hello ", 0
pkey db "press any key to continue", 0
kb db 0, 0
times 2048-($-$$) db 0