;TmrBeep.asm
;вывод ноты "Ми" через встроенный динамик
;tasm TmrBeep.asm
;tlink /t TmrBeep.obj
code	segment
	assume cs:code, ds:code
	org 100h
start:
;загрузка счетчика канала 2 нотой "Ми"
	mov al, mi
	out 42h, al
	mov al, mi+1
	out  42h, al
;включение сигнала и динамика
	in al, 61h
	or al, 00000011b
	out 61h, al
;формирование задержки
	mov cx, 0FFFFh
l1:	push cx
	mov cx, 03FFh
l2:	loop l2
	pop cx
	loop l1
;выключение сигнала и динамика
	in al, 61h
	and al, 11111100b
	out 61h, al
;завершение программы
	mov ax, 4C00h
	int 21h
;частота 0E24h - нота "Ми"
	mi db 24h, 0Eh
code	ends
	end start