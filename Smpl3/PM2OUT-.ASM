	.386p
SSeg	segment stack use16
	db 100h dup(?)
SSeg	ends
DSeg32	segment use32
	X dd 0AAAABBBBh, 0BBBBAAAAh
	Y dd 2 dup(?)
	M dd 0000FFFFh, 0FFFF0000h
	DSeg32	ends
CSeg16	segment use16
	assume	CS:CSeg16, DS:CSeg32, SS:SSeg
start:	push CSeg32
	pop ds
	in al, 92h
	or al, 2
	out 92h, al
	xor eax, eax
 	mov ax, cs
	shl eax, 4
	mov word ptr CS16Dsc+2, ax
	shr eax, 16
	mov byte ptr CS16Dsc+4, al
	mov ax, CSeg32
	shl eax, 4
	push eax
	mov word ptr CS32Dsc+2, ax
	shr eax, 16
	mov byte ptr CS32Dsc+4, al
	mov ax, DSeg32
	shl eax, 4
	mov word ptr DS32Dsc+2, ax
	shr eax, 16
	mov byte ptr DS32Dsc+4, al
	pop eax
	add eax, offset GDT
	mov dword ptr gdtr+2, eax
	lgdt fword ptr gdtr
	cli
	mov eax, cr0
 	or al, 1
	mov cr0, eax
	db 66h
	db 0EAh
	dd offset PMentry
	dw CS32Sel
RMret:	mov eax, cr0
	and al, 0FEh
	mov cr0, eax
	db 0EAh
	dw $+4
	dw CSeg16
	sti
	mov ah, 0
	int 16h
 	mov ah, 4Ch
	int 21h
CSeg16	ends
CSeg32	segment use32
	assume	cs:CSeg32, ds:DSeg32
GDT	label byte
	db 8 dup(0)
CS16Dsc	db 0FFh,0FFh,0,0,0,10011010b,0,0
CS32Dsc	db 0FFh,0FFh,0,0,0,10011010b,11001111b,0
DS32Dsc	db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
VSegDsc	db 0FFh,0FFh,0,80h,0Bh,10010010b,11001111b,0
 	GDT_l = $-GDT
gdtr	dw GDT_l-1
	dd ?
CS16Sel	equ 0000000000001000b
CS32Sel	equ 0000000000010000b
DS32Sel	equ 0000000000011000b
VSegSel	equ 0000000000100000b
PMentry:mov ax, DS32Sel
	mov ds, ax
	mov es, ax
	mov esi, offset X
	mov edi, offset Y
	mov ecx, 2
mloop:	lodsd
	and eax, M[esi-4]
	stosd
	loop mloop
	mov ax,VSegSel
	mov es,ax
	xor edi, edi
	mov eax, 07200720h
	mov ecx, 80*25*2/4
	rep stosd
	mov esi, offset Y
	xor edi, edi
	mov ecx, 2
obloop:	lodsd
	mov ebx, 80000000h
olloop:	test eax, ebx
	jnz bit1
	mov word ptr es:[edi], 0730h
	jmp NxtBit
bit1:	mov word ptr es:[edi], 0731h
NxtBit:	inc edi
	inc edi
	shr ebx, 1
	jnc olloop
	mov word ptr es:[edi], 0720h
	inc edi
	inc edi
	loop obloop
        db 0EAh
	dd offset RMret
	dw CS16Sel
CSeg32	ends
	end start