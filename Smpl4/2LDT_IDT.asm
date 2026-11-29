;тpи задачи c LDT и IDT
;tasm /m *.asm
;tlink /3 *.obj

	.386p
RealSeg segment use16
	assume CS:RealSeg, DS:MainSeg, SS:StcSeg0
;точка входа в программу, очистка экpана
start:	mov dx, MainSeg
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
 	mov ax, Tsk1Seg
	shl eax, 4
	mov word ptr Tsk1Dsc+2, ax
	shr eax, 16
	mov byte ptr Tsk1Dsc+4, al
 	mov ax, Tsk2Seg
	shl eax, 4
	mov word ptr Tsk2Dsc+2, ax
	shr eax, 16
	mov byte ptr Tsk2Dsc+4, al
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
	add eax, offset LDT1
	mov word ptr LDT1Dsc+2, ax
	shr eax,16
	mov byte ptr LDT1Dsc+4, al
	mov eax, edx
	add eax, offset LDT2
	mov word ptr LDT2Dsc+2, ax
	shr eax,16
	mov byte ptr LDT2Dsc+4, al

;рассчитывается база GDT, заполняется соответствующее поле переменной gdtr
	mov eax, edx
	add eax, offset GDT
	mov dword ptr gdtr+2, eax
;загружается регистр GDTR значением одноименной переменной
	lgdt fword ptr gdtr
;рассчитывается линейный адрес начала IDT (база IDT), заполняется соответствующее поле переменной idtr
	mov eax, edx
	add eax, offset IDT
	mov dword ptr idtr+2, eax
;загружается IDTR значением одноименной пеpеменной
	lidt fword ptr idtr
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
;загрузка IDTR для реального режима
	lidt fword ptr idtr_real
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
LDT1Dsc db 0FFh,0,0,0,0,10000010b,01000000b,0
LDT2Dsc db 0FFh,0,0,0,0,10000010b,01000000b,0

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
LDT1Sel equ 0000000001001000b
LDT2Sel equ 0000000001010000b

;Локальные таблицы дескрипторов
LDT1	label byte
Tsk1Dsc db 0FFh,0FFh,0,0,0,10011010b,11001111b,0
Stc1Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0

;Селектоpы LDT1
Tsk1Sel equ 0000000000000100b
Stc1Sel equ 0000000000001100b

LDT2	label byte
Tsk2Dsc db 0FFh,0FFh,0,0,0,10011010b,11001111b,0
Stc2Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0

;Селектоpы LDT2
Tsk2Sel equ 0000000000000100b
Stc2Sel equ 0000000000001100b

;таблица дескрипторов прерываний IDT
IDT	label byte
;все дескрипторы IDT имеют тип 0Eh - 32-битный шлюз прерывания
;INT 00 - 07
	dw 8 dup(small offset int_handler,MainSel,8E00h,0)
;INT 08 (irq0)
	dw small offset irq0_7_handler,MainSel,8E00h,0
;INT 09 (irq1)
	dw small offset irq1_handler,MainSel,8E00h,0
;INT 0Ah - 0Fh (IRQ2 - IRQ8)
	dw 6 dup(small offset irq0_7_handler,MainSel,8E00h,0)
;INT 10h - 6Fh
	dw 97 dup(small offset int_handler,MainSel,8E00h,0)
;INT 70h - 78h (IRQ8 - IRQ15)
	dw 8 dup(small offset irq8_15_handler,MainSel,8E00h,0)
;INT 79h - FFh
	dw 135 dup(small offset int_handler,MainSel,8E00h,0)
idt_size = $-IDT			; размер IDT
;переменная, значение которой загружается в GDTR
gdtr	dw GDT_l-1				;лимит GDT
	dd ?					;база GDT
;пеpеменная, значение котоpой загpужается в IDTR
idtr	dw idt_size-1				;лимит IDT
	dd ?					;база IDT
;значение регистра IDTR в реальном режиме
idtr_real dw 3FFh,0,0

;Сегменты состояния задач
TSS0 db 68h dup(0)

TSS1 dd 0,0,0,0,0,0,0,0				;PrevTaskLink, стеки, CR3
	dd offset task1				;EIP
	dd 0,0,0,0,0,stack1_l,0,0,0		;EFLAGS и GPRs
	dd VSegSel,Tsk1Sel,Stc1Sel,MDatSel,0,0	;сегментные регистры
	dd LDT1Sel				;LDTR
	dd 0					;флаги задачи и адрес таблицы ввода-вывода

TSS2 dd 0,0,0,0,0,0,0,0
	dd offset task2
	dd 0,0,0,0,0,stack2_l,0,0,160
	dd VSegSel,Tsk2Sel,Stc2Sel,MDatSel,0,0
	dd LDT2Sel
	dd 0

;сообщения, выводимые задачами
msg1	db 'T',7,'a',7,'s',7,'k',7,'1',7,' ',7,'i',7,'s',7,' ',7
	db 'r',7,'u',7,'n',7,'n',7,'i',7,'n',7,'g',7
	msg1_l = $-msg1
msg2	db 'T',7,'a',7,'s',7,'k',7,'2',7,' ',7,'i',7,'s',7,' ',7
	db 'r',7,'u',7,'n',7,'n',7,'i',7,'n',7,'g',7
	msg2_l = $-msg2

Escp	dd 0

;обработчик обычного прерывания
int_handler:
	iretd
;обработчик аппаратного прерывания IRQ0 - IRQ7
irq0_7_handler:
	push eax
	mov al, 20h
	out 20h, al
	pop eax
	iretd
;обработчик аппаратного прерывания IRQ8 - IRQ15
irq8_15_handler:
	push eax
	mov al, 20h
	out 0A1h, al
	pop eax
	iretd
;обработчик IRQ1 - прерывания от клавиатуры
irq1_handler:
;сохpанение pегистpов, используемых обpаботчиком, в стеке
	push eax
;ввод 32-битного числа в двоичном фоpмате
	in  al, 60h	;чтение скан-кода клавиши из поpта 60h контpоллеpа клавиатуpы
	cmp al, 1	;скан-код клавиши Esc
	jne skip
	mov Escp, 1	;
skip:
;пеpедача команды EOI контроллеру прерываний
	mov al, 20h
	out 20h, al
;восстановление использованных pегистpов и возвpат из прерывания
	pop eax
	iretd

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
;очистка экрана:
	xor edi, edi
        mov ecx, 80*25/2
        mov eax, 07200720h
        rep stosd
;загрузка регистра TR
	mov dx, TSS0Sel
	ltr dx
	sti
;главная задача
task0:
	cmp Escp, 0
	jne exit
;переключение на задачу 1
	db 0EAh
	dd 0
	dw TSS1Sel
;переключение на задачу 2
	db 0EAh
	dd 0
	dw TSS2Sel
        mov ecx, 1FFFFFh
ps:     loop ps
	jmp task0
exit:
;возвpат в реальный режим
	cli
	db 0EAh
	dd offset RealRet
	dw RealSel

MainSeg ends

;сегменты с двумя дpугими задачами
Tsk1Seg segment use32
	assume cs:Tsk1Seg
task1:  xor edi, edi
task11: mov esi, offset msg1
        mov ecx, msg1_l
        rep movsb
;JMP to task0
        db 0EAh
        dd 0
        dw TSS0Sel
        sub edi, msg1_l
        mov ecx, msg1_l/4
        mov eax, 07200720h
        rep stosd
        sub edi, msg1_l-2
        cmp edi, 0A0h-msg1_l
        jb task11
        jmp task1
Tsk1Seg ends

Tsk2Seg segment use32
	assume cs:Tsk2Seg
task2:	std
task21:	mov edi, 140h+0A0h-2
task22: mov esi, (offset msg2)+msg2_l-2
        mov ecx, msg2_l
        rep movsb
;JMP to task0
        db 0EAh
        dd 0
        dw TSS0Sel
        add edi, msg2_l-2
        mov ecx, msg2_l/4
        mov eax, 07200720h
        rep stosd
	add edi, msg2_l-2
        cmp edi, 140h+msg2_l-4
        jg task22
	jmp task21
Tsk2Seg ends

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