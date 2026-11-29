;heap.asm
;heap realization sample
HeapSize equ 400h
Nil	equ 0
Cell	struc
Val	dw ?
Ref2Nxt	dw ?
Cell	ends
Data	segment
Free	dw HeapSize
Data	ends
Heap	segment
HeapPtr dw ?
	dd HeapSize dup(?)
Heap	ends
Stck	segment stack
	dw 100h dup(?)
Stck	ends
code	segment
	assume cs:Code, ds:Data, es:Heap, ss:Stck
InitHp	proc
	push si
	push bx
	push cx
	mov cx, Heap
	mov es, cx
	mov cx, HeapSize
	mov bx, Nil
	mov si, 4*HeapSize-2
Init:	mov es:[si].Ref2Nxt, bx
	mov bx, si
	sub si, 4
	loop Init
	mov es:HeapPtr, bx
	pop cx
	pop bx
	pop si
	ret
InitHp	endp
Dispose	proc
	push es:HeapPtr
	pop es:[di].Ref2Nxt
	mov es:HeapPtr, di
	ret
Dispose	endp
New	proc
	mov di, es:HeapPtr
	cmp di, Nil
	je Empty
	push es:[di].Ref2Nxt
	pop es:HeapPtr
Empty:	ret
New	endp
begin:	mov dx, data
	mov ds, dx
	call InitHp
	call New
	cmp di, Nil
	je Skip
	dec Free
Skip:	call Dispose
	inc Free
	mov ax, 4c00h
	int 21h
code	ends
	end begin