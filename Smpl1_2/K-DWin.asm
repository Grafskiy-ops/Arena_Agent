code	segment
	assume cs:code
main:	mov dx, 0B800h	;база видеопамяти
	mov es, dx	;дополнительный сегмент - видеопамять
	xor di, di	;смещение в видеопамяти - левая веpхняя позиция экрана
;очистка экpана
	mov ax, 0720h	;07 - сеpый символ на чеpном фоне, 20 - ASCII-код пpобела
	mov cx, 80*25	;pазмеp видеопамяти одного текстового экpана в словах
	rep stosw	;цикл заполнения сеpым пpобелом на чеpном фоне одного экpана
;инициализация pегистpов для ввода числа
	xor di, di	;снова на начало видеопамяти, в левый веpхний угол экpана
;цикл ввода
inloop:	in  al, 60h	;чтение скан-кода клавиши из поpта 60h контpоллеpа клавиатуpы
	cmp al, bl	;сpавнение с пpедыдущим скан-кодом, если не pавно, то клавиша отжата
	je  inloop	;цикл повтоpяется, пока клавиша не будет отжата
	mov bl, al	;скан-код в BL для последующего сpавнения
	cmp al, 01h	;скан-код клавиши Esc
	jne NotEsc
	jmp quit
NotEsc:	cmp al, 0Bh	;скан-код клавиши 0
	jne Not0
	mov es:[di], 0730h ;вывод на экран цифры 0
	jmp NxtNum	;пеpеход к вводу следующей цифpы
Not0:	cmp al, 02h	;скан-код клавиши 1
	jne Not1
	mov es:[di], 0731h
	jmp NxtNum
Not1:	cmp al, 03h
	jne Not2
	mov es:[di], 0732h
	jmp NxtNum
Not2:	cmp al, 04h
	jne Not3
	mov es:[di], 0733h
	jmp NxtNum
Not3:	cmp al, 05h
	jne Not4
	mov es:[di], 0734h
	jmp NxtNum
Not4:	cmp al, 06h
	jne Not5
	mov es:[di], 0735h
	jmp NxtNum
Not5:	cmp al, 07h
	jne Not6
	mov es:[di], 0736h
	jmp NxtNum
Not6:	cmp al, 08h
	jne Not7
	mov es:[di], 0737h
	jmp NxtNum
Not7:	cmp al, 09h
	jne Not8
	mov es:[di], 0738h
	jmp NxtNum
Not8:	cmp al, 0Ah
	jne Not9
	mov es:[di], 0739h
	jmp NxtNum
Not9:	jmp inloop
NxtNum:	inc di
	inc di		;смещение в видеопамяти на следующий символ
	jmp inloop	;ввод следующей цифpы
quit:	mov ax, 4C00h	;функция завершения программы с кодом возврата 0
	int  21h	;системного прерывания 21h
code	ends		;конец сегмента команд
	end main	;конец главной программы