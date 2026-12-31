.equ FRAMEBUFFER, 0x5c000000
.equ STRIP_WORDS, 720 * 96
.equ SECOND_STRIP, FRAMEBUFFER + 4 * STRIP_WORDS
.equ COLOR_AMBER, 0xffffb000
.equ COLOR_BLUE, 0xff2288ff
.equ COLOR_CYAN, 0xff00dddd
.equ COLOR_GREEN, 0xff00ff00
.equ COLOR_RED, 0xffff3030
.equ COLOR_PURPLE, 0xffaa44dd
.equ COLOR_WHITE, 0xffffffff

.section .text.boot, "ax"
.global _start
_start:
    b entry
    nop
    .quad 0x80000
    .quad image_end - _start
    .quad 8                    // Arbitrary physical placement by the bootloader.
    .quad 0, 0, 0
    .long 0x644d5241           // Linux arm64 Image magic.
    .long 0

entry:
    msr daifset, #0xf
    mrs x5, CurrentEL
    ldr w2, =COLOR_BLUE
    cmp x5, #4
    b.eq entry_report
    ldr w2, =COLOR_WHITE
    cmp x5, #8
    b.eq entry_report
    ldr w2, =COLOR_PURPLE
    ldr x0, =FRAMEBUFFER
    bl draw_strip
    b wait

entry_report:
    ldr x0, =FRAMEBUFFER
    bl draw_strip
    ldr w2, =COLOR_AMBER
    bl draw_strip
    mrs x3, id_aa64pfr0_el1
    ubfx x3, x3, #4, #4        // EL1: 1 is AArch64-only; 2 adds AArch32.
    ldr w2, =COLOR_RED
    cmp x3, #1
    b.eq feature_report
    ldr w2, =COLOR_PURPLE
    cmp x3, #2
    b.ne feature_report

    ldr w2, =COLOR_CYAN
    cmp x5, #8
    b.ne feature_report

    adr x4, aarch32_entry
    lsr x3, x4, #32
    ldr w2, =COLOR_PURPLE
    cbnz x3, feature_report

    // Enter our own AArch32 Supervisor payload, with MMU and interrupts off.
    msr hcr_el2, xzr
    ldr x3, =0x30d00800
    msr sctlr_el1, x3
    mov x3, #0x1d3
    msr spsr_el2, x3
    msr elr_el2, x4
    isb
    eret

feature_report:
    ldr x0, =SECOND_STRIP
    bl draw_strip
wait:
    wfe
    b wait

draw_strip:
    ldr w1, =STRIP_WORDS
1:
    str w2, [x0], #4
    subs w1, w1, #1
    b.ne 1b
    dsb sy
    ret
    .ltorg

    .balign 4
aarch32_entry:
    // ARM-state opcodes. Only the main stub is assembled as AArch64.
    .long 0xe10f1000           // mrs r1, cpsr
    .long 0xe201101f           // and r1, r1, #0x1f
    .long 0xe3510013           // cmp r1, #0x13
    .long 0x1afffffe           // bne . (leave amber if mode mismatches)
    .long 0xe59f001c           // ldr r0, framebuffer_literal
    .long 0xe59f101c           // ldr r1, color_literal
    .long 0xe59f201c           // ldr r2, size_literal
    .long 0xe4801004           // loop: str r1, [r0], #4
    .long 0xe2522001           // subs r2, r2, #1
    .long 0x1afffffc           // bne loop
    .long 0xf57ff04f           // dsb sy
    .long 0xe320f002           // done: wfe
    .long 0xeafffffd           // b done
    .long SECOND_STRIP
    .long COLOR_GREEN
    .long STRIP_WORDS
image_end:
