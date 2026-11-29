;PM1Hello.asm
;пpогpамма выводит сообщение "Hello from PM" в защищенном pежиме
;tasm /m PM1Hello.asm
;tlink /3 PM1Hello.obj
	.386p	;чтобы можно было использовать системные команды IA-32
;сегмент стека
SSeg	segment stack use16
	db 100h dup(?)
SSeg	ends
;сегмент кода, котоpый начинает выполняться после запуска пpогpаммы в pеальном pежиме
CSeg16	segment use16
	assume	CS:CSeg16, DS:CSeg32, SS:SSeg
;точка входа в программу, инициализация DS
start:	push CSeg32
	pop ds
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
	mov ax, CSeg32
	shl eax, 4
	push eax
	mov word ptr CS32Dsc+2, ax
	mov word ptr DS32Dsc+2, ax
	shr eax, 16
	mov byte ptr CS32Dsc+4, al
	mov byte ptr DS32Dsc+4, al
;рассчитывается линейный адрес начала GDT (база GDT), заполняется соответствующее поле переменной gdtr
	pop eax
	add eax,offset GDT
	mov dword ptr gdtr+2, eax
;загружается регистр GDTR значением одноименной переменной
	lgdt fword ptr gdtr
;запрещаются маскируемые прерывания
	cli
;устанавливается бит PE - процессор с этого момента в защищенном режиме
	mov eax, cr0
	or al, 1
	mov cr0, eax
;JMP в код защищенного режима
	db 66h
	db 0EAh
	dd offset PMentry
	dw CS32Sel
;точка возврата из кода защищенного режима, сбрасывается бит PE - процессор в реальном режиме
RMret:	mov eax, cr0
	and al, 0FEh
	mov cr0, eax
	db 0EAh
	dw $+4
	dw CSeg16
;разрешаются маскируемые прерывания
	sti
	mov ah, 0
	int 16h
;завершение работы программы
 	mov ah, 4Ch
	int 21h
CSeg16	ends
;сегмент кода защищенного режима
CSeg32	segment use32
	assume	cs:CSeg32
;сообщение, выводимое в защищенном режиме
msg	db 'H',7,'e',7,'l',7,'l',7,'o',7,' ',7,'f'
	db 7,'r',7,'o',7,'m',7,' ',7,'P',7,'M',7
	msg_l = $-msg                             ;длина сообщения
	rest_scr = (80*25*2-msg_l)/4              ;остаток экрана
;Глобальная таблица дескрипторов
GDT	label byte                                
	db 8 dup(0)                               ;дескриптор 0
CS16Dsc	db 0FFh,0FFh,0,0,0,10011010b,0,0          ;дескриптор 1
CS32Dsc	db 0FFh,0FFh,0,0,0,10011010b,11001111b,0  ;дескриптор 2
DS32Dsc	db 0FFh,0FFh,0,0,0,10010010b,11001111b,0  ;дескриптор 3
VSegDsc	db 0FFh,0FFh,0,80h,0Bh,10010010b,11001111b,0;дескриптор 4 (Video)
	GDT_l = $-GDT                             ;длина GDT
;переменная, значение которой загружается в GDTR
gdtr	dw GDT_l-1                                ;лимит GDT
	dd ?                                      ;база GDT
CS16Sel	equ 0000000000001000b                     ;селектор дескриптора 1
CS32Sel	equ 0000000000010000b                     ;селектор дескриптора 2
DS32Sel	equ 0000000000011000b                     ;селектор дескриптора 3
VSegSel	equ 0000000000100000b                     ;селектор дескриптора 4
;точка входа в код защищенного режима
PMentry:
;инициализация сегментных регистров
	mov ax, DS32Sel
	mov ds, ax
	mov ax, VSegSel
	mov es, ax
;инициализация указателя на сообщение
	mov esi, offset	msg
;инициализация указателя на начало видеопамяти
	xor edi, edi
;инициализация счетчика длиной сообщения
	mov ecx, msg_l
;вывод сообщения
	rep movsb
;заполнение оставшейся части экрана пробелами
	mov eax, 07200720h
	mov ecx, rest_scr
	rep stosd
;JMP в код реального режима
	db 0EAh
	dd offset RMret
	dw CS16Sel
CSeg32	ends
	end start