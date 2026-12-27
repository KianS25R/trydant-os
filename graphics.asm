

section .text

egraphics:
	mov ax, 0x0013
	int 0x10
	mov ax, 0xA000
	mov es, ax
	ret
	
drawpix:
	push dx
	mov ax, si
	mul word [gconst]
	add ax, bx
	mov di, ax
	mov byte [es:di], cl
	pop dx
	ret

drawhline:
	push dx
	mov ax, si
	mul word [gconst]
	add ax, bx
	mov di, ax
	pop dx
	mov al, dl
	cld
	rep stosb
	ret
	
drawvline:
	mov bp, 1
	push dx
	mov ax, si
	mul word [gconst]
	add ax, bx
	mov di, ax
	pop dx
	mov byte [es:di], dl
	.loop:
		cmp bp, cx
		je .done
		push dx
		mov ax, si
		add ax, bp
		mul word [gconst]
		add ax, bx
		mov di, ax
		pop dx
		mov byte [es:di], dl
		inc bp
		jmp .loop
	.done:
		ret
		



gconst dw 0x140
