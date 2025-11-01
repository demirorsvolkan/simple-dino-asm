org 100h

jmp start


;customize
obstacle_height equ 10        ; obstacle height
jump_height equ 50            ; dino jump height
speed dw 45000               ; game speed
obstacle_color db 0x1F       ; obstacle color
ground_color db 0x1F         ; ground color
game_text db "game over", 0  ; game over message

mod dw 0                     ; 0 = not jumping, 1 = jumping
step dw 0                    ; jump step counter
dino_x dw 160                ; dino X position
dino_y dw 84                 ; dino Y position
obstacle_x dw 0              ; obstacle X position
obstacle_y dw ground_y - obstacle_height ; obstacle Y position
ground_y equ 100             ; ground Y coordinate
i dw 0
j dw 0


start:
    mov ax, 13h         ; set graphics mode
    int 10h

    mov ax, 0A000h      ; video RAM segment
    mov es, ax          

    mov ax, cs          
    mov ds, ax          

    call draw_ground     ; draw ground line
    call draw_dino       ; draw initial dino
    call main_loop       ; enter main game loop

    jmp $                ; infinite loop (halt program)


main_loop:
    call check_keyboard          ; check space key
    call jump_dino_main          ; one jump step
    call move_obstacle           ; move obstacle one step
    call check_collision_x       ; check dino obstacle collision
    call delay_loop              ; delay (game speed)
    jmp main_loop                ; repeat main loop


delay_loop:
    mov cx, [speed]                ; load speed value
.delay:
    loop .delay                  ; loop CX times
    ret                          


check_collision_x:
    mov ax, [dino_x]            ; dino X position
    mov bx, ax
    add bx, 16                  ; dino right edge

    cmp bx, [obstacle_x]        ; dino right < obstacle left?
    jl .no_collision            ; no collision

    mov bx, [obstacle_x]        ; obstacle X position
    add bx, 1                   ; obstacle right edge

    cmp ax, bx                  ; dino left > obstacle right?
    jg .no_collision            ; no collision

    jmp check_collision_y       ; check Y collision

check_collision_y:
    mov ax, [dino_y]            ; dino Y position
    mov bx, ax
    add bx, 16                  ; dino bottom edge

    mov cx, [obstacle_y]        ; obstacle Y position
    mov dx, cx
    add dx, 10                  ; obstacle bottom edge

    cmp bx, cx                  ; dino bottom < obstacle top?
    jl .no_collision            ; no collision

    cmp ax, dx                  ; dino top > obstacle bottom?
    jg .no_collision            ; no collision

    jmp collision_handler       ; collision detected

.no_collision:
    ret

collision_handler:
    mov ah, 0          
    mov al, 3                   ; switch to text mode
    int 10h

    mov bh, 0                   ; page 0
    mov dh, 12                  ; row
    mov dl, 35                  ; column
    mov ah, 02h                 ; set cursor
    int 10h

    mov si, offset game_text    ; message address

.print_loop:
    lodsb                       ; load char
    cmp al, 0                   ; end of string?
    je .done                    ; exit if yes

    mov ah, 0Eh                 ; print function
    mov bh, 0                   ; page 0
    mov bl, 15                  ; white color
    int 10h                     ; print char

    jmp .print_loop             ; next char

.done:
    mov ah, 00h                 ; wait for key
    int 16h
    ret      


jump_dino2:
    mov [step], jump_height + 1 ; jump step count
    mov [mod], 1                ; enable jump mode
    ret


jump_dino_main:
    cmp [mod], 1              ; jump mode active?
    jne .end_jump

    cmp [step], 0             ; steps left?
    jle .end_jump

    cmp [step], (jump_height/2)+1; pause at top
    je .hold_top

    cmp [step], jump_height/2 ; going down?
    jle .falling

    mov [i], 1
    call .up_dino
    dec [step]
    ret

.falling:
    mov [j], 1
    call .down_dino
    dec [step]
    ret

.hold_top:
    dec [step]
    ret

.end_jump:
    mov [mod], 0              ; disable jump mode
    ret


jump_dino:
    call .up_dino             ; move up
    call .down_dino           ; move down

.up_dino:
    call draw_dino_black      ; erase
    sub [dino_y], 1           ; move up
    call draw_dino            ; redraw
    sub [i], 1
    cmp [i], 1
    jge .up_dino
    ret

.down_dino:
    call draw_dino_black      ; erase
    add [dino_y], 1           ; move down
    call draw_dino
    sub [j], 1
    cmp [j], 1
    jge .down_dino
    ret


draw_dino:
    push ax
    push cx
    push di
    push si

    mov ax, [dino_y]         ; Y position
    mov bx, [dino_x]         ; X position
    mov di, bx
    mov cx, 320
    mul cx
    add di, ax               ; offset = y * 320 + x

    mov si, offset dino      ; bitmap address
    mov cx, 16
draw_row:
    push cx
    mov cx, 16
    rep movsb                ; draw 16 bytes
    add di, 320-16           ; next row
    pop cx
    loop draw_row

    pop si
    pop di
    pop cx
    pop ax
    ret


draw_dino_black:
    push ax
    push cx
    push di
   
    mov ax, [dino_y]
    add ax, 15
    mov bx, [dino_x]
    mov di, bx
    mov cx, 320
    mul cx
    add di, ax               ; offset = y * 320 + x

    mov al, 0                ; black color
    mov cx, 16
draw_row_black:
    push cx
    mov cx, 16
    rep stosb                ; draw 16 bytes (black)
    sub di, 336              ; move one row up
    pop cx
    loop draw_row_black

    pop di
    pop cx
    pop ax
    ret


check_keyboard:
    
    mov ah, 01h              ; check if a key is pressed
    int 16h
    jz return_point          ; if not, return

    mov ah, 00h              ; read key
    int 16h
    
    cmp al, 0x20             ; space key?
    jne return_point

    mov ax, [mod]            ; check jump mode
    cmp ax, 0
    jne return_point

    call jump_dino2          ; jump
    call delay_loop          ; short delay

return_point:
    ret

draw_ground:
    push ax
    push bx
    push cx
    push dx
    push es
    push di

    mov ax, 0xA000       ; video memory segment
    mov es, ax

    mov dx, [ground_y]   ; ground Y coordinate
    mov ax, dx
    mov bx, 320          ; screen width
    mul bx
    mov di, ax           ; DI = start of ground line

    mov al, [ground_color]; ground color
    mov cx, 320          ; number of pixels to draw

ground_loop:
    mov es:[di], al      ; draw pixel
    inc di
    loop ground_loop

    pop di
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret


move_obstacle:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov ax, 0xA000       ; video memory segment
    mov es, ax

    mov cx, [obstacle_x] ; X coordinate
    mov ax, [obstacle_y] ; Y coordinate
    mov dx, ax
    mov si, 0

    
.clear_loop:
    mov ax, [obstacle_y]       ; Y position
    add ax, si                 ; next row
    mov bx, 320                ; screen width
    mul bx                     ; Y * 320
    add ax, cx                 ; + X
    mov di, ax                 ; offset

    mov al, 0                  ; black
    mov es:[di], al
    mov es:[di+1], al

    inc si
    cmp si, obstacle_height
    jne .clear_loop

    sub cx, 1                  ; move left
    mov [obstacle_x], cx

    mov si, 0
    mov ax, [obstacle_x]
    add ax, 2
    cmp ax, 0
    jle add_320

.draw_loop:
    mov ax, [obstacle_y]       ; Y position
    add ax, si                 ; next row
    mov bx, 320                ; screen width
    mul bx                     ; Y * 320
    add ax, cx                 ; + X
    mov di, ax                 ; offset

    mov al, [obstacle_color]   ; color
    mov es:[di], al
    mov es:[di+1], al

    inc si
    cmp si, obstacle_height
    jne .draw_loop

    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

add_320:
    mov [obstacle_x], 318      ; reset X
    jmp .draw_loop             ; redraw

; dinosaur bitmap
dino:
    db 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x1F,0x1F,0x1F,0x1F,0x1F,0x1F,0x00
    db 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F
    db 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x1F
    db 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F
    db 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x1F,0x1F,0x1F,0x00
    db 0x00,0x1E,0x00,0x00,0x00,0x00,0x1F,0x1F,0x00,0x00,0x00,0x1F,0x1F,0x00,0x00,0x00
    db 0x1E,0x00,0x1F,0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00
    db 0x1E,0x00,0x1F,0x00,0x1F,0x1F,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00
    db 0x1E,0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00
    db 0x1E,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00
    db 0x00,0x1F,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x00
    db 0x00,0x00,0x1F,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x1F,0x00,0x00,0x00,0x00,0x00
    db 0x00,0x00,0x00,0x1F,0x1F,0x00,0x00,0x00,0x1F,0x1F,0x00,0x00,0x00,0x00,0x00,0x00
    db 0x00,0x00,0x00,0x00,0x1F,0x00,0x00,0x1F,0x1F,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db 0x00,0x00,0x00,0x00,0x1F,0x1F,0x00,0x1F,0x1F,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db 0x00,0x00,0x00,0x00,0x1F,0x1F,0x00,0x1F,0x1F,0x1F,0x00,0x00,0x00,0x00,0x00,0x00
