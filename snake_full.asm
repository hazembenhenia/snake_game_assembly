; ============================================================
; PROJET : JEU SNAKE EN ASSEMBLEUR 8086
; Fichier : snake_full.asm
; ENSI - Module Architecture des Microprocesseurs - II1
; ============================================================
; Compilation : nasm -f bin snake_full.asm -o snake_full.com
; ============================================================

org 100h
jmp start

; ============================================================
; DONNEES
; ============================================================

snake_x db 40,39,38,37,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

snake_y db 12,12,12,12,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db  0, 0, 0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

length  db 4
dir     db 1
dead    db 0
food_x  db 20
food_y  db 10
score_lo db 0
score_hi db 0
rng_lo  db 34h
rng_hi  db 12h

score_str db 'SCORE: 00000', 0
msg_go    db 'GAME OVER !', 0
msg_sc    db 'Score final: ', 0
msg_rt    db 'Appuyez sur une touche...', 0

; ============================================================
; DEBUT DU PROGRAMME
; ============================================================

start:
    mov ax, 0013h
    int 10h

    mov ah, 01h
    mov ch, 20h
    int 10h

    call place_food

main_loop:
    call input
    call update
    call check_food
    call check_collision
    call draw
    call draw_score
    call delay

    mov al, [dead]
    cmp al, 0
    je main_loop

    call game_over
    mov ax, 4C00h
    int 21h

; ============================================================
; CLAVIER
; ============================================================

input:
    mov ah, 01h
    int 16h
    jz no_key
    mov ah, 00h
    int 16h

    cmp al, 1Bh
    je exit_game

    cmp ah, 4Dh
    je set_right
    cmp ah, 4Bh
    je set_left
    cmp ah, 48h
    je set_up
    cmp ah, 50h
    je set_down

    cmp al, 100         ; 'd'
    je set_right
    cmp al, 113         ; 'q'
    je set_left
    cmp al, 122         ; 'z'
    je set_up
    cmp al, 115         ; 's'
    je set_down
    ret

exit_game:
    mov ax, 0003h
    int 10h
    mov ax, 4C00h
    int 21h

set_right:
    mov al, [dir]
    cmp al, 2
    je no_key
    mov al, 1
    mov [dir], al
    ret

set_left:
    mov al, [dir]
    cmp al, 1
    je no_key
    mov al, 2
    mov [dir], al
    ret

set_up:
    mov al, [dir]
    cmp al, 4
    je no_key
    mov al, 3
    mov [dir], al
    ret

set_down:
    mov al, [dir]
    cmp al, 3
    je no_key
    mov al, 4
    mov [dir], al
    ret

no_key:
    ret

; ============================================================
; MISE A JOUR SERPENT
; ============================================================

update:
    mov cl, [length]
    xor ch, ch
    dec cx
    jz update_head
    mov si, cx

shift_loop:
    mov di, si
    dec di
    mov al, [snake_x + di]
    mov [snake_x + si], al
    mov al, [snake_y + di]
    mov [snake_y + si], al
    dec si
    jnz shift_loop

update_head:
    mov al, [dir]
    cmp al, 1
    je move_r
    cmp al, 2
    je move_l
    cmp al, 3
    je move_u
    cmp al, 4
    je move_d
    ret

move_r:
    mov al, [snake_x]
    inc al
    mov [snake_x], al
    ret

move_l:
    mov al, [snake_x]
    dec al
    mov [snake_x], al
    ret

move_u:
    mov al, [snake_y]
    dec al
    mov [snake_y], al
    ret

move_d:
    mov al, [snake_y]
    inc al
    mov [snake_y], al
    ret

; ============================================================
; NOURRITURE
; ============================================================

check_food:
    mov al, [snake_x]
    mov bl, [food_x]
    cmp al, bl
    jne no_food
    mov al, [snake_y]
    mov bl, [food_y]
    cmp al, bl
    jne no_food

    ; Grandir
    mov al, [length]
    cmp al, 99
    jge skip_grow
    inc al
    mov [length], al
skip_grow:

    ; Score + 10
    mov al, [score_lo]
    add al, 10
    mov [score_lo], al
    mov al, [score_hi]
    adc al, 0
    mov [score_hi], al

    call place_food

no_food:
    ret

; ============================================================
; COLLISION
; ============================================================

check_collision:
    mov al, [snake_x]
    cmp al, 0
    je die
    cmp al, 255
    je die

    mov al, [snake_y]
    cmp al, 0
    je die
    cmp al, 255
    je die
    cmp al, 199
    ja die

    ; Corps
    mov cl, [length]
    xor ch, ch
    cmp cx, 1
    je no_coll
    dec cx
    mov al, [snake_x]
    mov bl, [snake_y]
    mov si, 1

body_loop:
    mov ah, [snake_x + si]
    cmp al, ah
    jne next_seg
    mov ah, [snake_y + si]
    cmp bl, ah
    je die

next_seg:
    inc si
    dec cx
    jnz body_loop

no_coll:
    ret

die:
    mov al, 1
    mov [dead], al
    ret

; ============================================================
; DESSIN
; ============================================================

draw:
    mov ax, 0A000h
    mov es, ax

    ; Effacer
    xor di, di
    mov cx, 64000
    xor al, al
    rep stosb

    ; Bords
    xor di, di
    mov cx, 320
    mov al, 15
    rep stosb

    mov di, 63680
    mov cx, 320
    mov al, 15
    rep stosb

    xor di, di
    mov cx, 200
border_lr:
    mov al, 15
    stosb               ; Ecrit AL en ES:DI, DI++
    dec di              ; Annule increment -> DI = debut de ligne
    push di             ; Sauvegarder debut de ligne
    add di, 319         ; DI pointe sur dernier pixel de la ligne
    stosb               ; Ecrire bord droit
    dec di              ; Annule increment
    pop di              ; Restaurer debut de ligne
    add di, 320         ; Ligne suivante
    dec cx
    jnz border_lr

    ; Nourriture
    mov al, [food_y]
    xor ah, ah
    mov bx, 320
    mul bx
    mov di, ax
    mov al, [food_x]
    xor ah, ah
    add di, ax
    mov al, 4
    stosb
    dec di

    ; Serpent
    mov cl, [length]
    xor ch, ch
    xor si, si

draw_loop:
    mov al, [snake_y + si]
    xor ah, ah
    mov bx, 320
    mul bx
    mov di, ax
    mov al, [snake_x + si]
    xor ah, ah
    add di, ax

    cmp si, 0
    je draw_head_pix
    mov al, 2
    stosb
    dec di
    jmp draw_next_pix
draw_head_pix:
    mov al, 10
    stosb
    dec di

draw_next_pix:
    inc si
    dec cx
    jnz draw_loop
    ret

; ============================================================
; SCORE (affichage)
; ============================================================

draw_score:
    ; Calculer score 16 bits dans AX
    mov al, [score_hi]
    mov ah, 0
    mov bx, 256
    mul bx
    mov bx, ax
    mov al, [score_lo]
    mov ah, 0
    add ax, bx

    ; Convertir en 5 chiffres ASCII dans score_str+7
    lea di, [score_str]
    add di, 11          ; Dernier chiffre (index 11)

    mov bx, 10
    mov cx, 5
conv_loop:
    xor dx, dx
    div bx
    add dl, 48          ; '0' = 48
    mov [di], dl
    dec di
    dec cx
    jnz conv_loop

    ; Curseur ligne 0 col 1
    mov ah, 02h
    xor bh, bh
    mov dh, 0
    mov dl, 1
    int 10h

    lea si, [score_str]
print_sc:
    mov al, [si]
    cmp al, 0
    je done_sc
    mov ah, 0Eh
    xor bh, bh
    int 10h
    inc si
    jmp print_sc
done_sc:
    ret

; ============================================================
; NOURRITURE ALEATOIRE
; ============================================================

place_food:
    ; random X
    mov al, [rng_lo]
    mov ah, [rng_hi]
    mov bx, 1103h
    mul bx
    add ax, 3167h
    mov [rng_lo], al
    mov [rng_hi], ah
    xor dx, dx
    mov bx, 316
    div bx
    inc dx
    inc dx
    mov [food_x], dl

    ; random Y
    mov al, [rng_lo]
    mov ah, [rng_hi]
    mov bx, 2053h
    mul bx
    add ax, 5849h
    mov [rng_lo], al
    mov [rng_hi], ah
    xor dx, dx
    mov bx, 196
    div bx
    inc dx
    inc dx
    mov [food_y], dl
    ret

; ============================================================
; TEMPORISATION
; ============================================================

delay:
    push cx
    mov cx, 3
delay_out:
    push cx
    mov cx, 0FFFFh
delay_in:
    loop delay_in
    pop cx
    dec cx
    jnz delay_out
    pop cx
    ret

; ============================================================
; GAME OVER
; ============================================================

game_over:
    mov ax, 0003h
    int 10h

    mov ah, 06h
    xor al, al
    xor cx, cx
    mov dx, 184Fh
    mov bh, 07h
    int 10h

    mov ah, 02h
    xor bh, bh
    mov dh, 8
    mov dl, 34
    int 10h
    lea si, [msg_go]
    call print_str

    mov ah, 02h
    xor bh, bh
    mov dh, 10
    mov dl, 30
    int 10h
    lea si, [msg_sc]
    call print_str

    ; Score en AX
    mov al, [score_hi]
    mov ah, 0
    mov bx, 256
    mul bx
    mov bx, ax
    mov al, [score_lo]
    mov ah, 0
    add ax, bx
    call print_word_dec

    mov ah, 02h
    xor bh, bh
    mov dh, 12
    mov dl, 27
    int 10h
    lea si, [msg_rt]
    call print_str

    mov ah, 00h
    int 16h
    ret

print_str:
    mov al, [si]
    cmp al, 0
    je end_str
    mov ah, 0Eh
    xor bh, bh
    int 10h
    inc si
    jmp print_str
end_str:
    ret

print_word_dec:
    push bx
    push cx
    push dx
    mov bx, 10
    xor cx, cx
pw_div:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne pw_div
pw_print:
    pop dx
    add dl, 48
    mov al, dl
    mov ah, 0Eh
    xor bh, bh
    int 10h
    dec cx
    jnz pw_print
    pop dx
    pop cx
    pop bx
    ret

; ============================================================
; FIN
; ============================================================
