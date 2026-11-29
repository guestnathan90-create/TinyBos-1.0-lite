[BITS 16]
[ORG 0x7C00]

start:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00
    mov [boot_drive], dl

    ; 1) Charger le kernel (5 secteurs = 2560 octet) à 0x1000:0x0000 (physique 0x1000)
    mov ax, 0x1000
    mov es, ax
    xor bx, bx
    mov ah, 0x02
    mov al, 5
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot-drive]
    int 0x13
    jc disk fail

    ; Passer en mode protégé 32 bits
    cli
    lgdt [gdt_descriptor]
    mov eax, cr0
    or eax 1
    mov cr0, eaxjmp CODE_SEG:init_pm

    disk_fail:
        mov ah, 0x0e
        mov al, 'H'
        int 0x10

        mov ah, 0x0e
        mov al, 'E'
        int 0x10

        mov ah, 0x0e
        mov al, 'L'
        int 0x10

        mov ah, 0x0e
        mov al, 'L'
        int 0x10

        mov ah, 0x0e
        mov al, 'L'
        int 0x10

        mov ah, 0x0e
        mov al, 'O'
        int 0x10

    ; GDT minimale (Null, Code 32-bit, Data 32-bit)
    gdt_start:
        dq 0x0000000000000000
    gdt_code:
        dw 0xFFFF, 0x0000
        db 0x00, 0b10010010, 0b11001111, 0x00
    gdt_data:
        dw 0xFFFF, 0x0000
        db 0x00, 0b10010010, 0b11001111, 0x00
    gdt_end:

    gdt_descriptor:
        dw gdt_end -gdt_start - 1
        dd gdt_start

    CODE_SEG equ gdt_code - gdt_start
    DATA_SEG equ gdt_data - gdt_start
    boot_drive db 0

    [BITS 32]
    init_pm:
        mov ax, DATA_SEG
        mov ds, ax
        mov es, ax
        mov fs, ax
        mov gs, ax
        mov ss, ax
        mov esp, 0x90000

        jmp 0x10000

    times 510 - ($ - $$) db 0
    dw 0xAA55 