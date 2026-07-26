# quine in x64 linux asm
# (c) 2026 m3m0m2 (on github)
#
# use:
#   gcc -nostdlib -static quine.s -o quine
#   ./quine > quine2.s
#   diff quine.s quine2.s   # no difference
#
# rbp stack:
# rbp + 20h    = prefix code
# rbp + 18h    = suffix code
# rbp + 10h    = prefix data
# rbp +  8h    = suffix data
# rbp          = base
#
# r8 stack:
# r8 - 0        = addr of last ptr = r8 - 8*n
# r8 - 8*1      = ptr str_1
# ...
# r8 - 8*n      = str_n
#
# Limitations:
# - backslash is not escaped in string, alias as / in comments
# - double quote is not escaped, referred to as Q in comments

.global _start
.intel_syntax noprefix
_start:
    # 22 = Q
    # 20 = space
    # 2e = .
    # string = 73 74 72 69 6e 67
    mov rax, 0x2220676e69           # ing Q
    push rax
    mov rax, 0x7274732e20202020     # 4*space .str
    push rax                        # 4*space .string Q     data prefix 16 bytes
    push 0x0a22                     # Q/n       data suffix
    push 0x0                        #           code prefix
    push 0x0a                       # /n        code suffix
    push 0x464f4523                 # #EOF

    call base
base:
    mov rbp, rsp
    lea r8, [rbp - 0x200]   # second stack base

    mov rsi, [rbp]
    call load_strs

    lea r12, [rbp+8*2]
    call write_strs         # print code

    lea r12, [rbp+8*4]
    call write_strs         # print data

    jmp exit

load_strs:
    pop r10         # r10 = ret addr
    mov r11, rsp    # r11 = old rsp
    mov rsp, r8     # go to second stack
    mov rdi, [rbp]
    add rdi, strings - base
1:
    push rdi
    mov eax, DWORD PTR [rdi]
    cmp eax, [rbp+8*1]      # reached #EOF
    je 2f
    call strlen         # rdi=string
    jmp 1b
2:
    mov [r8], rdi       # last pointer
    mov rsp, r11
    jmp r10

# in r12: string suffix
#         r11+8 = string prefix
write_strs:
    xor ebx, ebx
1:
    dec rbx
    lea rsi, [r12+8]        # data prefix
    call write_str
    mov rsi, [r8 + 8*rbx]
    call write_str          # str_{-rbx-1}
    #lea rsi, [rbp+8*4]     # data suffix
    lea rsi, [r12]          # data suffix
    call write_str
    mov rsi, [r8 + 8*rbx]
    cmp [r8], rsi           # last string
    jne 1b
    ret

# in rdi: string
# out
#   rax: string length
#   rdi: addr after /0
#   rcx: -(strlen + 1)
strlen:
    xor eax, eax
    xor ecx, ecx
    dec rcx         # rcx = -1
    repne scasb
    sub rax, rcx    # strlen+2
    dec rax
    dec rax
    ret

# in rsi: string
# affects:
#   rdx, rdi, rax
write_str:
    mov rdi, rsi
    call strlen
    mov rdx, rax
    mov rdi, 1          # out fd stdout
    mov rax, 1          # write
    syscall
    ret

exit:
    xor rdi, rdi
    mov rax, 60         # exit
    syscall

strings:
#EOF
    .string "# quine in x64 linux asm"
    .string "# (c) 2026 m3m0m2 (on github)"
    .string "#"
    .string "# use:"
    .string "#   gcc -nostdlib -static quine.s -o quine"
    .string "#   ./quine > quine2.s"
    .string "#   diff quine.s quine2.s   # no difference"
    .string "#"
    .string "# rbp stack:"
    .string "# rbp + 20h    = prefix code"
    .string "# rbp + 18h    = suffix code"
    .string "# rbp + 10h    = prefix data"
    .string "# rbp +  8h    = suffix data"
    .string "# rbp          = base"
    .string "#"
    .string "# r8 stack:"
    .string "# r8 - 0        = addr of last ptr = r8 - 8*n"
    .string "# r8 - 8*1      = ptr str_1"
    .string "# ..."
    .string "# r8 - 8*n      = str_n"
    .string "#"
    .string "# Limitations:"
    .string "# - backslash is not escaped in string, alias as / in comments"
    .string "# - double quote is not escaped, referred to as Q in comments"
    .string ""
    .string ".global _start"
    .string ".intel_syntax noprefix"
    .string "_start:"
    .string "    # 22 = Q"
    .string "    # 20 = space"
    .string "    # 2e = ."
    .string "    # string = 73 74 72 69 6e 67"
    .string "    mov rax, 0x2220676e69           # ing Q"
    .string "    push rax"
    .string "    mov rax, 0x7274732e20202020     # 4*space .str"
    .string "    push rax                        # 4*space .string Q     data prefix 16 bytes"
    .string "    push 0x0a22                     # Q/n       data suffix"
    .string "    push 0x0                        #           code prefix"
    .string "    push 0x0a                       # /n        code suffix"
    .string "    push 0x464f4523                 # #EOF"
    .string ""
    .string "    call base"
    .string "base:"
    .string "    mov rbp, rsp"
    .string "    lea r8, [rbp - 0x200]   # second stack base"
    .string ""
    .string "    mov rsi, [rbp]"
    .string "    call load_strs"
    .string ""
    .string "    lea r12, [rbp+8*2]"
    .string "    call write_strs         # print code"
    .string ""
    .string "    lea r12, [rbp+8*4]"
    .string "    call write_strs         # print data"
    .string ""
    .string "    jmp exit"
    .string ""
    .string "load_strs:"
    .string "    pop r10         # r10 = ret addr"
    .string "    mov r11, rsp    # r11 = old rsp"
    .string "    mov rsp, r8     # go to second stack"
    .string "    mov rdi, [rbp]"
    .string "    add rdi, strings - base"
    .string "1:"
    .string "    push rdi"
    .string "    mov eax, DWORD PTR [rdi]"
    .string "    cmp eax, [rbp+8*1]      # reached #EOF"
    .string "    je 2f"
    .string "    call strlen         # rdi=string"
    .string "    jmp 1b"
    .string "2:"
    .string "    mov [r8], rdi       # last pointer"
    .string "    mov rsp, r11"
    .string "    jmp r10"
    .string ""
    .string "# in r12: string suffix"
    .string "#         r11+8 = string prefix"
    .string "write_strs:"
    .string "    xor ebx, ebx"
    .string "1:"
    .string "    dec rbx"
    .string "    lea rsi, [r12+8]        # data prefix"
    .string "    call write_str"
    .string "    mov rsi, [r8 + 8*rbx]"
    .string "    call write_str          # str_{-rbx-1}"
    .string "    #lea rsi, [rbp+8*4]     # data suffix"
    .string "    lea rsi, [r12]          # data suffix"
    .string "    call write_str"
    .string "    mov rsi, [r8 + 8*rbx]"
    .string "    cmp [r8], rsi           # last string"
    .string "    jne 1b"
    .string "    ret"
    .string ""
    .string "# in rdi: string"
    .string "# out"
    .string "#   rax: string length"
    .string "#   rdi: addr after /0"
    .string "#   rcx: -(strlen + 1)"
    .string "strlen:"
    .string "    xor eax, eax"
    .string "    xor ecx, ecx"
    .string "    dec rcx         # rcx = -1"
    .string "    repne scasb"
    .string "    sub rax, rcx    # strlen+2"
    .string "    dec rax"
    .string "    dec rax"
    .string "    ret"
    .string ""
    .string "# in rsi: string"
    .string "# affects:"
    .string "#   rdx, rdi, rax"
    .string "write_str:"
    .string "    mov rdi, rsi"
    .string "    call strlen"
    .string "    mov rdx, rax"
    .string "    mov rdi, 1          # out fd stdout"
    .string "    mov rax, 1          # write"
    .string "    syscall"
    .string "    ret"
    .string ""
    .string "exit:"
    .string "    xor rdi, rdi"
    .string "    mov rax, 60         # exit"
    .string "    syscall"
    .string ""
    .string "strings:"
    .string "#EOF"
