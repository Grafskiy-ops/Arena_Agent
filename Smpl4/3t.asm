;тpи задачи, одна главная
;tasm /m *.asm
;tlink /x /3 *.obj

	.386p
CSeg16 segment use16
	assume CS:CSeg16, DS:CSeg32, SS:SSeg0
;точка входа в программу, инициализация DS
start:	mov ax, 3
	int 10h
	mov dx, CSeg32
	mov ds, dx
;включается адресная линия A20
	in al, 92h
	or al, 2
	out 92h, al
;рассчитываются и заполняются поля базы дескрипторов сегментов
	xor eax, eax
 	mov ax, cs
	shl eax, 4
	mov word ptr CS16Dsc+2, ax
	shr eax, 16
	mov byte ptr CS16Dsc+4, al
	mov ax, SSeg0
	shl eax, 4
	mov word ptr SSg0Dsc+2, ax
	shr eax, 16
	mov byte ptr SSg0Dsc+4, al
	mov ax, SSeg1
	shl eax, 4
	mov word ptr SSg1Dsc+2, ax
	shr eax, 16
	mov byte ptr SSg1Dsc+4, al
	mov ax, SSeg2
	shl eax, 4
	mov word ptr SSg2Dsc+2, ax
	shr eax, 16
	mov byte ptr SSg2Dsc+4, al
	mov ax, CSeg32
	shl eax, 4
	mov edx, eax
	mov word ptr CS32Dsc+2, ax
	mov word ptr DS32Dsc+2, ax
	shr eax, 16
	mov byte ptr CS32Dsc+4, al
	mov byte ptr DS32Dsc+4, al
	mov eax, edx
	add eax, offset TSS0
	mov word ptr TSS0Dsc+2, ax
	shr eax,16
	mov byte ptr TSS0Dsc+4, al
	mov eax, edx
	add eax, offset TSS1
	mov word ptr TSS1Dsc+2, ax
	shr eax,16
	mov byte ptr TSS1Dsc+4, al
	mov eax, edx
	add eax, offset TSS2
	mov word ptr TSS2Dsc+2,ax
	shr eax,16
	mov byte ptr TSS2Dsc+4,al

;рассчитывается база GDT, заполняется соответствующее поле переменной gdtr
	mov eax, edx
	add eax, offset GDT
	mov dword ptr gdtr+2, eax
;загружается регистр GDTR значением одноименной переменной
	lgdt fword ptr gdtr
;запрещаются маскируемые прерывания
	cli
;устанавливается бит PE
	mov eax, cr0
	or al, 1
	mov cr0, eax
;JMP в код защищенного режима
	db 66h
	db 0EAh
	dd offset PMentry
	dw CS32Sel
;точка возврата из кода защищенного режима, сбрасывается бит PE
RMret: mov eax, cr0
	and al, 0FEh
	mov cr0, eax
	db 0EAh
	dw $+4
	dw CSeg16
;настраиваются сегментные регистры для реального режима
	mov ax,CSeg32
	mov ds,ax
	mov ax,0B800h
	mov es,ax
	mov ax,SSeg0
	mov ss,ax
	mov sp,stack0_l
;разрешаются маскируемые прерывания
	sti
;завершение работы программы
 	mov ah, 4Ch
	int 21h
CSeg16 ends
;сегмент кода защищенного режима
CSeg32 segment use32
	assume cs:CSeg32
;Глобальная таблица дескрипторов
GDT	label byte
	db 8 dup(0)								;дескриптор 0
CS16Dsc db 0FFh,0FFh,0,0,0,10011010b,0,0
CS32Dsc db 0FFh,0FFh,0,0,0,10011010b,11001111b,0
DS32Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
VSegDsc db 0FFh,0FFh,0,80h,0Bh,10010010b,11001111b,0
SSg0Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
SSg1Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
SSg2Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
TSS0Dsc db 067h,0,0,0,0,10001001b,01000000b,0
TSS1Dsc db 067h,0,0,0,0,10001001b,01000000b,0
TSS2Dsc db 067h,0,0,0,0,10001001b,01000000b,0
	GDT_l = $-GDT				;длина GDT
;переменная, значение которой загружается в GDTR
gdtr	dw GDT_l-1				;лимит GDT
	dd ?					;база GDT

CS16Sel equ 0000000000001000b
CS32Sel equ 0000000000010000b
DS32Sel equ 0000000000011000b
VSegSel equ 0000000000100000b
SSg0Sel equ 0000000000101000b
SSg1Sel equ 0000000000110000b
SSg2Sel equ 0000000000111000b
TSS0Sel equ 0000000001000000b
TSS1Sel equ 0000000001001000b
TSS2Sel equ 0000000001010000b

TSS0 db 68h dup(0)

TSS1 dd 0,0,0,0,0,0,0,0				;PrevTaskLink, стеки, CR3
	dd offset task1				;EIP
	dd 0,0,0,0,0,stack1_l,0,0,0		;EFLAGS и GPRs
	dd VSegSel,CS32Sel,SSg1Sel,DS32Sel,0,0	;сегментные регистры
	dd 0					;LDTR
	dd 0					;флаги задачи и адрес таблицы ввода-вывода

TSS2 dd 0,0,0,0,0,0,0,0				;PrevTaskLink, стеки, CR3
	dd offset task2				;EIP
	dd 0,0,0,0,0,stack2_l,0,0,160		;EFLAGS и GPRs
	dd VSegSel,CS32Sel,SSg2Sel,DS32Sel,0,0	;сегментные регистры
	dd 0					;LDTR
	dd 0					;флаги задачи и адрес таблицы ввода-вывода

;точка входа в код защищенного режима
PMentry:
;инициализация сегментных регистров
	mov dx, DS32Sel
	mov ds, dx
	mov dx, VSegSel
	mov es, dx
	mov dx, SSg0Sel
	mov ss, dx
	mov esp, stack0_l
	xor edi, edi
	xor ebx, ebx
;загрузить TSS0Sel в регистр TR
	mov dx, TSS0Sel
	ltr dx
task0:
;переключение на задачу 1
	db 0EAh
	dd 0
	dw TSS1Sel
;переключение на задачу 2
	db 0EAh
	dd 0
	dw TSS2Sel

	inc bl
	cmp bl, 8
	jb task0

;возвpат в реальный режим
	db 0EAh
	dd offset RMret
	dw CS16Sel

task1:
	mov word ptr es:[edi], 0731h
	add edi, 320
;переключение на задачу 0
	db 0EAh
	dd 0
	dw TSS0Sel
	jmp task1
;задача 2
task2:
	mov word ptr es:[edi], 0732h
	add edi, 320
;переключение на задачу 0
	db 0EAh
	dd 0
	dw TSS0Sel
	jmp task2
CSeg32 ends
;сегмент стека
SSeg0 segment stack use16
	stack0 db 100h dup(?)			;стек задачи 0
	stack0_l = $-stack0
SSeg0 ends
SSeg1 segment stack use16
	stack1 db 100h dup(?)			;стек задачи 1
	stack1_l = $-stack1
SSeg1 ends
SSeg2 segment stack use16
	stack2 db 100h dup(?)			;стек задачи 2
	stack2_l = $-stack2
SSeg2 ends
	end start
