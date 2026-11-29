cseg	segment
	assume cs:cseg, ds:cseg
; текст сообщения с атрибутами, которое будет выведено на экран
message	db 'H',7,'e',7,'l',7,'l',7,'o',7,',',7,' ',7,'W',7,'o',7,'r',7,'l',7,'d',7,'!',7
message_l = $-message			; длина сообщения в байтах
rest_scr = (80*25*2-message_l)/2	; длина оставшейся части экрана в словах
start:	mov dx, 0B800h
	mov es, dx
	mov dx, cseg
	mov ds, dx
	mov si, offset message		; DS:SI - сообщение
	xor di, di			; ES:DI - видеопамять
	mov cx, message_l		; CX - длина
	rep movsb			; вывод на экран
	mov ax, 0720h			; символ 20h с атрибутами 07
	mov cx, rest_scr		; остаток экрана
	rep stosw			; очистить остаток экрана
pause:	in al, 60h      ;цикл, пауза для пpосмотpа pезультата
	cmp al, 01h	;пауза заканчивается по нажатию Esc
	jne pause
	mov ax, 4C00h
	int 21h
cseg	ends
	end start
