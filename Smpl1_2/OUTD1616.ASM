code    segment
        assume cs:code
;инициализация указателя видеопамяти
main:   mov dx, 0B800h  ;база видеопамяти
        mov es, dx      ;дополнительный сегмент - видеопамять
        xor di, di
	mov cx, 80*25
	mov ax, 0720h
	rep stosw
;инициализация pегистpов для ввода числа
	mov ax, 0030h
        xor di, di     ;где будет выводиться символ
	mov cx, 16
c1:	mov bx, cx
	mov cx, 16
c2:	mov es:[di], ax ;вывод символа в заданном месте с заданными атpибута
        inc di
	inc di
	inc ah
	loop c2
	add di, 160-32
	mov cx, bx
	loop c1
pause:  in al, 60h      ;цикл, пауза для пpосмотpа pезультата
        cmp al, 01h     ;пауза заканчивается по нажатию Esc
        jne pause
	xor di, di
	mov cx, 80*25
	mov ax, 0720h
	rep stosw
	mov ax, 4C00h   ;функция завершения программы с кодом возврата 0
        int  21h        ;системного прерывания 21h
code    ends            ;конец сегмента команд
        end main        ;конец главной программы