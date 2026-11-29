;paging.asm
;tasm /m paging.asm
;tlink /x /3 paging.obj
	.386p	;чтобы можно было использовать системные команды IA-32
;сегмент стека:
SSeg segment stack use16
	db 100h dup(?)
SSeg ends
;сегмент кода, котоpый начинает выполняться после запуска пpогpаммы в pеальном pежиме:
CSeg16 segment use16
	assume CS:CSeg16, DS:CSeg32, SS:SSeg
;точка входа в программу, инициализация DS:
start:	push CSeg32
	pop ds
;включается адресная линия A20:
;	in al, 92h
;	or al, 2
;	out 92h, al
;рассчитываются и заполняются поля базы дескрипторов сегментов CSeg16, CSeg32 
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
;рассчитывается линейный адрес начала GDT (база GDT), заполняется соответствующее поле переменной gdtr:
	pop eax
	push eax
	add eax, offset GDT
	mov dword ptr gdtr+2, eax
;загружается регистр GDTR значением одноименной переменной:
	lgdt fword ptr gdtr
;определяется линейный адрес сообщения:
	pop esi
	add esi, offset msg
;запрещаются маскируемые прерывания:
	cli
;устанавливается бит PE - процессор с этого момента в защищенном режиме:
	mov eax, cr0
	or al, 1
	mov cr0, eax
;JMP в код защищенного режима:
	db 66h
	db 0EAh
	dd offset PMentry
	dw CS32Sel
;точка возврата из кода защищенного режима, сбрасывается бит PE - процессор в реальном режиме:
RMret:	mov eax, cr0
	and eax, 0FFFFFFFEh
	mov cr0, eax
	db 0EAh
	dw $+4
	dw CSeg16
;разрешаются маскируемые прерывания:
	sti
;выход из программы:
	mov ah, 1
	int 21h
;завершение работы программы:
 	mov ah, 4Ch
	int 21h
CSeg16 ends

;сегмент кода защищенного режима:
CSeg32 segment use32
	assume	cs:CSeg32
;Глобальная таблица дескрипторов:
GDT	label byte                                
	db 8 dup(0)                               ;дескриптор 0
CS16Dsc	db 0FFh,0FFh,0,0,0,10011010b,0,0          ;дескриптор 1
CS32Dsc	db 0FFh,0FFh,0,0,0,10011010b,11001111b,0  ;дескриптор 2
FlatDsc	db 0FFh,0FFh,0,0,0,10010010b,11001111b,0  ;дескриптор 3
	GDT_l = $-GDT                             ;длина GDT
;переменная, значение которой загружается в GDTR:
gdtr	dw GDT_l-1                                ;лимит GDT
	dd ?                                      ;база GDT
CS16Sel	equ 0000000000001000b                     ;селектор дескриптора 1
CS32Sel	equ 0000000000010000b                     ;селектор дескриптора 2
FlatSel	equ 0000000000011000b                     ;селектор дескриптора 3

;точка входа в код защищенного режима:
PMentry:
;инициализация сегментных регистров:
	mov ax, FlatSel
	mov es, ax
;	mov ax, CS32Sel
	mov ds, ax
; создать каталог страниц:
	mov edi, 10000000h	;его физический адрес - 256 Мб
	mov eax, 10001003h	;адрес таблицы 0 = 256 Мб + 4 Кб
	stosd			;записать первый элемент каталога
	mov ecx, 1023		;остальные элементы каталога -
	xor eax, eax		;нули
	rep stosd
; заполнить таблицу страниц 0:
	mov eax, 00000003h	;0 - адрес страницы 0
	mov ecx, 1024	;число страниц в таблице
page_table:
	stosd			;записать элемент таблицы
	add eax, 00001000h	;добавить к адресу 4096 байтов
	loop page_table		;и повторить для всех элементов
;поместить адрес каталога страниц в CR3:
	mov eax, 10000000h	;базовый адрес = 256 Мб
	mov cr3, eax
;включить страничную адресацию:
	mov eax, cr0
	or eax, 80000000h
	mov cr0, eax
	mov edi, 0B8000h
;инициализация счетчика длиной сообщения
	mov ecx, msg_l
;вывод сообщения
	rep movsb
;заполнение оставшейся части экрана пробелами
	mov eax, 07200720h
	mov ecx, rest_scr
	rep stosd
	mov eax, cr0
	and eax, 7FFFFFFFh
	mov cr0, eax
	xor eax, eax
	mov cr3, eax
;JMP в код реального режима
	db 0EAh
	dd offset RMret
	dw CS16Sel
;сообщение, выводимое в режиме страничной адресации
msg	db 'H',7,'e',7,'l',7,'l',7,'o',7,' ',7,'f',7,'r',7,'o',7,'m',7,' ',7,'P',7,'a',7,'g',7,'i',7,'n',7,'g',7,' ',7,'M',7,'o',7,'d',7,'e',7,'!',7
	msg_l = $-msg                             ;длина сообщения
	rest_scr = (80*25*2-msg_l)/4              ;остаток экрана
CSeg32	ends
	end start