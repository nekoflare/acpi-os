/*
 * Livepatch support objects, linked only into LIVEPATCH=1 kernels.
 *
 * The arena receives patch images at run time. It is NOBITS, so it costs
 * no file space, and link.ld gives it a page-aligned R+X segment of its own
 * right after .text, well within rel32 reach of every patchable entry. The
 * kernel only ever writes it through the direct map.
 *
 * The layout hash is the SHA-256 of the AMLAOT slot layout (layout.txt).
 * Linking it in makes the GNU build ID, which hashes the whole image, cover
 * the context layout as well as the code.
 */

#ifndef LIVEPATCH_ARENA_SIZE
#define LIVEPATCH_ARENA_SIZE 0x200000
#endif

    .section .livepatch_arena, "ax", @nobits
    .balign 4096
    .skip LIVEPATCH_ARENA_SIZE

    .section .rodata.livepatch_layout, "a", @progbits
    .globl livepatch_layout_hash
livepatch_layout_hash:
    .ascii LIVEPATCH_LAYOUT_HASH
    .byte 0

    .section .note.GNU-stack, "", @progbits
