/*
 * atariprg.ld - linker script for TOS executables with m68k-atari-elf
 *
 * This file is distributed under the GPL, version 2 or at your
 * option any later version.  See doc/license.txt for details.
 */

/* The output must be linked with --emit-relocs and without -s, then converted
 * with m68k-atari-elf-prg. That tool requires the sections .prgheader, .text,
 * .data and .bss to be present, with addresses starting at 0.
 */

OUTPUT_FORMAT("elf32-m68k")
OUTPUT_ARCH(m68k)
ENTRY(_start)

SECTIONS
{
    . = 0;

    /* The entry point is at the start of TEXT: first object on command line */
    .text :
    {
        *(.text .text.*)
        . = ALIGN(4);
    }

    /* Executables don't have a .rodata segment. */
    .data : ALIGN(4)
    {
        __data = .;
        *(.rodata .rodata.*)
        *(.data .data.*)
        . = ALIGN(4);
    }

    .bss : ALIGN(4)
    {
        __bss = .;
        *(.bss .bss.* COMMON)
        . = ALIGN(4);
        __ebss = .;
    }

    /* TOS executable header. Its address doesn't matter. */
    .prgheader :
    {
        SHORT(0x601a)           /* magic */
        LONG(__data)            /* TEXT size */
        LONG(__bss - __data)    /* DATA size */
        LONG(__ebss - __bss)    /* BSS size */
        LONG(0)                 /* symbol table size */
        LONG(0)                 /* reserved */
        LONG(7)                 /* flags: fastload, Alt-RAM load and malloc */
        SHORT(0)                /* 0 = relocation info present */
    }

    /DISCARD/ :
    {
        *(.comment)
        *(.debug*)
        *(.eh_frame*)
    }
}
