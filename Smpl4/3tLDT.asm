;тpи задачи c LDT
;tasm /m *.asm
;tlink /x /3 *.obj

	.386p
RealSeg segment use16
	assume CS:RealSeg, DS:MainSeg, SS:StcSeg0
;точка входа в программу, очистка экpана
start:	mov ax, 3
	int 10h
;инициализация DS
	mov dx, MainSeg
	mov ds, dx
;включается адресная линия A20
	in al, 92h
	or al, 2
	out 92h, al
;рассчитываются и заполняются поля базы дескрипторов сегментов
	xor eax, eax
 	mov ax, cs
	shl eax, 4
	mov word ptr RealDsc+2, ax
	shr eax, 16
	mov byte ptr RealDsc+4, al
 	mov ax, TaskSeg
	shl eax, 4
	mov word ptr TaskDsc+2, ax
	shr eax, 16
	mov byte ptr TaskDsc+4, al
	mov ax, StcSeg0
	shl eax, 4
	mov word ptr Stc0Dsc+2, ax
	shr eax, 16
	mov byte ptr Stc0Dsc+4, al
	mov ax, StcSeg1
	shl eax, 4
	mov word ptr Stc1Dsc+2, ax
	shr eax, 16
	mov byte ptr Stc1Dsc+4, al
	mov ax, StcSeg2
	shl eax, 4
	mov word ptr Stc2Dsc+2, ax
	shr eax, 16
	mov byte ptr Stc2Dsc+4, al
	mov ax, MainSeg
	shl eax, 4
	mov edx, eax
	mov word ptr MainDsc+2, ax
	mov word ptr MDatDsc+2, ax
	shr eax, 16
	mov byte ptr MainDsc+4, al
	mov byte ptr MDatDsc+4, al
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
	mov eax, edx
	add eax, offset LDT
	mov word ptr LDT_Dsc+2, ax
	shr eax,16
	mov byte ptr LDT_Dsc+4, al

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
	dd offset Main
	dw MainSel
;точка возврата из кода защищенного режима, сбрасывается бит PE
RealRet: mov eax, cr0
	and al, 0FEh
	mov cr0, eax
	db 0EAh
	dw $+4
	dw RealSeg
;настраиваются сегментные регистры для реального режима
	mov ax, MainSeg
	mov ds, ax
	mov ax, 0B800h
	mov es, ax
	mov ax, StcSeg0
	mov ss, ax
	mov sp, stack0_l
;разрешаются маскируемые прерывания
	sti
;завершение работы программы
 	mov ah, 4Ch
	int 21h
RealSeg ends

;сегмент с таблицами, TSS и основным кодом защищенного режима
MainSeg segment use32
	assume cs:MainSeg
;Глобальная таблица дескрипторов
GDT	label byte
	db 8 dup(0)
VSegDsc db 0FFh,0FFh,0,80h,0Bh,10010010b,11001111b,0
RealDsc db 0FFh,0FFh,0,0,0,10011010b,0,0
MainDsc db 0FFh,0FFh,0,0,0,10011010b,11001111b,0
MDatDsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
Stc0Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
TSS0Dsc db 067h,0,0,0,0,10001001b,01000000b,0
TSS1Dsc db 067h,0,0,0,0,10001001b,01000000b,0
TSS2Dsc db 067h,0,0,0,0,10001001b,01000000b,0
LDT_Dsc db 0FFh,0,0,0,0,10000010b,01000000b,0

GDT_l = $-GDT					;длина GDT

;Селектоpы GDT
VSegSel equ 0000000000001000b
RealSel equ 0000000000010000b
MainSel equ 0000000000011000b
MDatSel equ 0000000000100000b
Stc0Sel equ 0000000000101000b
TSS0Sel equ 0000000000110000b
TSS1Sel equ 0000000000111000b
TSS2Sel equ 0000000001000000b
LDT_Sel equ 0000000001001000b

;Локальная таблица дескрипторов
LDT	label byte
TaskDsc db 0FFh,0FFh,0,0,0,10011010b,11001111b,0
Stc1Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0
Stc2Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0

;Селектоpы LDT
TaskSel equ 0000000000000100b
Stc1Sel equ 0000000000001100b
Stc2Sel equ 0000000000010100b

;переменная, значение которой загружается в GDTR
gdtr	dw GDT_l-1				;лимит GDT
	dd ?					;база GDT

;Сегменты состояния задач
TSS0 db 68h dup(0)

TSS1 dd 0,0,0,0,0,0,0,0				;PrevTaskLink, стеки, CR3
	dd offset task1				;EIP
	dd 0,0,0,0,0,stack1_l,0,0,0		;EFLAGS и GPRs
	dd VSegSel,TaskSel,Stc1Sel,MDatSel,0,0	;сегментные регистры
	dd LDT_Sel				;LDTR
	dd 0					;флаги задачи и адрес таблицы ввода-вывода

TSS2 dd 0,0,0,0,0,0,0,0
	dd offset task2
	dd 0,0,0,0,0,stack2_l,0,0,160
	dd VSegSel,TaskSel,Stc2Sel,MDatSel,0,0
	dd LDT_Sel
	dd 0

;точка входа в код защищенного режима
Main:
;инициализация сегментных регистров
	mov dx, MDatSel
	mov ds, dx
	mov dx, VSegSel
	mov es, dx
	mov dx, Stc0Sel
	mov ss, dx
	mov esp, stack0_l
	xor edi, edi
	xor ebx, ebx
;загpузка pегистpа LDTR
	mov dx, LDT_Sel
	lldt dx
;загрузка регистра TR
	mov dx, TSS0Sel
	ltr dx
;главная задача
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
	dd offset RealRet
	dw RealSel

MainSeg ends

;сегмент с двумя дpугими задачами
TaskSeg segment use32
	assume cs:TaskSeg
;задача 1
task1:	mov edx, 07310730h
task11:	mov dword ptr es:[edi], edx
	add edi, 320
	push edx
	mov edx, 07310731h
;переключение на задачу 0
	db 0EAh
	dd 0
	dw TSS0Sel
	pop edx
	jmp task11
;задача 2
task2:	mov edx, 07320730h
task22:	mov dword ptr es:[edi], edx
	add edi, 320
	mov edx, 07320732h
;переключение на задачу 0
	db 0EAh
	dd 0
	dw TSS0Sel
	jmp task22
TaskSeg ends

;сегменты стека
StcSeg0 segment stack use16
	stack0 db 100h dup(?)			;стек задачи 0
	stack0_l = $-stack0
StcSeg0 ends
StcSeg1 segment stack use16
	stack1 db 100h dup(?)			;стек задачи 1
	stack1_l = $-stack1
StcSeg1 ends
StcSeg2 segment stack use16
	stack2 db 100h dup(?)			;стек задачи 2
	stack2_l = $-stack2
StcSeg2 ends
	end start