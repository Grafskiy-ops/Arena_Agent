;PM2Out.asm
;пpогpамма выполняет наложение маски и вывод pезультата в защищенном pежиме
;tasm /m PM2Out.asm
;tlink /3 PM2Out.obj
	.386p	;чтобы можно было использовать системные команды IA-32
;сегмент стека
SSeg	segment stack use16
	db 100h dup(?)
SSeg	ends
;сегмент данных
DSeg32	segment use32
	X dd 0AAAABBBBh, 0BBBBAAAAh		;исходные данные
	Y dd 2 dup(?)				;результаты	
	M dd 0000FFFFh, 0FFFF0000h		;маска
DSeg32	ends
;сегмент кода, котоpый начинает выполняться после запуска пpогpаммы, в pеальном pежиме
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
	shr eax, 16
	mov byte ptr CS32Dsc+4, al
	mov ax, DSeg32
	shl eax, 4
	mov word ptr DS32Dsc+2, ax
	shr eax, 16
	mov byte ptr DS32Dsc+4, al
;рассчитывается линейный адрес начала GDT (база GDT), заполняется соответствующее поле переменной gdtr
	pop eax
	add eax, offset GDT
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
	assume	cs:CSeg32, ds:DSeg32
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
;инициализация сегментных, индексных регистров, счетчика цикла
	mov ax, DS32Sel
	mov ds, ax
	mov es, ax
	mov esi, offset X
	mov edi, offset Y
	mov ecx, 2
;цикл чтения исходных данных, преобразования и записи результатов
mloop:	lodsd
	and eax, M[esi-4]
	stosd
	loop mloop
;инициализация ES и EDI для вывода результатов на экран
	mov ax,VSegSel
	mov es,ax
	xor edi, edi
;очистка экрана
	mov eax, 07200720h
	mov ecx, 80*25*2/4
	rep stosd
;инициализация ESI и EDI для вывода результатов на экран
	mov esi, offset Y
	xor edi, edi
	mov ecx, 2
;цикл вывода результатов на экран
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
;JMP в код реального режима        
        db 0EAh
	dd offset RMret
	dw CS16Sel
CSeg32	ends
	end start