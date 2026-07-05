; 编译: nasm -f win32 ASMGUI.asm -o ASMGUI.obj
; 链接: link /SUBSYSTEM:WINDOWS /ENTRY:main /NODEFAULTLIB ASMGUI.obj user32.lib kernel32.lib

[BITS 32]
[EXTERN _CreateWindowExA@48]
[EXTERN _DefWindowProcA@16]
[EXTERN _DispatchMessageA@4]
[EXTERN _GetMessageA@16]
[EXTERN _LoadCursorA@8]
[EXTERN _PostQuitMessage@4]
[EXTERN _RegisterClassExA@4]
[EXTERN _ShowWindow@8]
[EXTERN _TranslateMessage@4]
[EXTERN _ExitProcess@4]
[EXTERN _MessageBoxA@16]          ; 用于显示错误信息
[GLOBAL main]

section .data
    class_name db 'MyWindowClass',0
    window_title db 'Asm GUI',0
    error_msg db '窗口创建失败！',0

    ; WNDCLASSEX 结构
    wc:
        .cbSize        dd 48
        .style         dd 3         ; CS_HREDRAW | CS_VREDRAW
        .lpfnWndProc   dd WndProc
        .cbClsExtra    dd 0
        .cbWndExtra    dd 0
        .hInstance     dd 0
        .hIcon         dd 0
        .hCursor       dd 0
        .hbrBackground dd 5         ; COLOR_WINDOW + 1
        .lpszMenuName  dd 0
        .lpszClassName dd class_name
        .hIconSm       dd 0

    ; MSG 结构
    msg:
        .hwnd    dd 0
        .message dd 0
        .wParam  dd 0
        .lParam  dd 0
        .time    dd 0
        .pt      dd 0, 0

section .text
main:
    ; 1. 获取默认光标
    push 32512                     ; IDC_ARROW
    push 0
    call _LoadCursorA@8
    mov [wc.hCursor], eax

    ; 2. 注册窗口类
    push wc
    call _RegisterClassExA@4
    ; 注意: 返回值非零表示成功，这里为了简化不检查

    ; 3. 创建窗口
    push 0
    push 0
    push 0
    push 0
    push 600
    push 800
    push 100            ;X
    push 100            ;Y
    push 0x16CF0000               
    push window_title             
    push class_name
    push 0
    call _CreateWindowExA@48

    ; 4. 检查窗口句柄是否有效
    cmp eax, 0
    je creation_failed
    mov [msg.hwnd], eax

    ; 5. 显示窗口
    push 5                         ; SW_SHOW
    push eax
    call _ShowWindow@8

    ; 6. 消息循环
message_loop:
    push 0
    push 0
    push 0
    push msg
    call _GetMessageA@16
    cmp eax, 0
    je program_exit

    push msg
    call _TranslateMessage@4

    push msg
    call _DispatchMessageA@4
    jmp message_loop

creation_failed:
    ; 如果创建失败，显示一个错误消息框
    push 0
    push 0
    push error_msg
    push 0
    call _MessageBoxA@16
    jmp program_exit

program_exit:
    push 0
    call _ExitProcess@4

; 窗口过程
WndProc:
    cmp dword [esp+8], 2           ; WM_DESTROY
    jnz default_handler

    push 0
    call _PostQuitMessage@4
    xor eax, eax
    ret 16

default_handler:
    ; 直接跳转到默认窗口过程
    jmp _DefWindowProcA@16