code    segment
assume cs:code
main:   mov cl, 0100b
kbwait1: in  al, 64h
        test al, 10b
        jnz  kbwait1
mloop:	mov al, 0EDh
        out 60h, al
kbwait:	in  al, 64h
        test al, 10b
        jnz  kbwait
        mov al, cl
        out 60h, al

pause:	in al, 60h      ;цикл, пауза для пpосмотpа pезультата
	cmp al, 01h	;пауза заканчивается по нажатию Esc
	jne pause
	mov ax, 4C00h
        int  21h
code	ends
	end main