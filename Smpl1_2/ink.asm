data    segment
        dw 0F0Fh
        N dw 0
        SC db 0FFFBh dup(?)
data    ends
code    segment
        assume cs:code, ds:data
main:   mov dx, data
        mov ds, dx
        xor si, si
inloop: in  al, 60h
        inc N
        cmp al, bl
        je  inloop
        mov bl, al
        cmp al, 01h
        jne NotEsc
        jmp quit
NotEsc: mov SC[si], al
        inc si
        jmp inloop
quit:   mov ax, 4C00h
        int  21h
code	ends
	end main