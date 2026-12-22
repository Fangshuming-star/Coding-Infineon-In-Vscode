/* Zero-filled trap vector tables for TC264 (TC26xB): CPU0 @0x80000100, CPU1 @0x800F6000. */
.section .trapvec0,"a",@progbits
.space 0x100, 0
.section .trapvec1,"a",@progbits
.space 0x100, 0
