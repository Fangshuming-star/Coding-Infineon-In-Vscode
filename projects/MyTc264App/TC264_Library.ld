/*
 * TC264 (TC26xB) GNU ld linker script for Seekfree TC264 Library (GCC port).
 * Layout mirrors Lcf_Tasking_Tricore_Tc.lsl:
 *   PFlash0 0x80000000..0x800FFFFF (1M), PFlash1 0x80100000..0x8027FFFF (1536K, unused here)
 *   BMHD_0 @0x80000000, reset .start @0x80000020, BMHD_1 @0x80020000
 *   trapvec0 @0x80000100, trapvec1 @0x800F6000
 *   interrupt table @0x800F4000 (shared by CPU0/CPU1 via __INTTAB_CPU0/1)
 *   DSRAM0 0x70000000 (72K, CPU0 stacks/CSA), DSRAM1 0x60000000 (120K, default data + CPU1 stacks/CSA)
 *   default host = CPU1 (global .data/.bss in DSRAM1)
 */
OUTPUT_FORMAT("elf32-tricore")
OUTPUT_ARCH(tricore)
ENTRY(_START)

MEMORY
{
  pfls0        (rx) : ORIGIN = 0x80000000, LENGTH = 0x100000
  dsram1_data  (rw) : ORIGIN = 0x60000000, LENGTH = 0x1A600
}

SECTIONS
{
  /* Boot mode headers (in flash, programmed together with the image) */
  .bmhd_0 0x80000000 : { KEEP(*(.bmhd_0)) } > pfls0
  /* Reset stub: CPU0 starts here (BMHD STADBM = 0x80000020) */
  .start 0x80000020 : { KEEP(*(.start)) } > pfls0
  /* Trap vector tables */
  .trapvec0 0x80000100 : { KEEP(*(.trapvec0)) } > pfls0
  .bmhd_1 0x80020000 : { KEEP(*(.bmhd_1)) } > pfls0
  .trapvec1 0x800F6000 : { KEEP(*(.trapvec1)) } > pfls0

  /* Interrupt vector table (CPU0/CPU1 share base 0x800F4000): 256 slots x 32 bytes */
  .intvec_tc0_0 0x800F4000 : { KEEP(*(.intvec_tc0_0)) } > pfls0
  .intvec_tc0_1 0x800F4020 : { KEEP(*(.intvec_tc0_1)) } > pfls0
  .intvec_tc0_2 0x800F4040 : { KEEP(*(.intvec_tc0_2)) } > pfls0
  .intvec_tc0_3 0x800F4060 : { KEEP(*(.intvec_tc0_3)) } > pfls0
  .intvec_tc0_4 0x800F4080 : { KEEP(*(.intvec_tc0_4)) } > pfls0
  .intvec_tc0_5 0x800F40A0 : { KEEP(*(.intvec_tc0_5)) } > pfls0
  .intvec_tc0_6 0x800F40C0 : { KEEP(*(.intvec_tc0_6)) } > pfls0
  .intvec_tc0_7 0x800F40E0 : { KEEP(*(.intvec_tc0_7)) } > pfls0
  .intvec_tc0_8 0x800F4100 : { KEEP(*(.intvec_tc0_8)) } > pfls0
  .intvec_tc0_9 0x800F4120 : { KEEP(*(.intvec_tc0_9)) } > pfls0
  .intvec_tc0_10 0x800F4140 : { KEEP(*(.intvec_tc0_10)) } > pfls0
  .intvec_tc0_11 0x800F4160 : { KEEP(*(.intvec_tc0_11)) } > pfls0
  .intvec_tc0_12 0x800F4180 : { KEEP(*(.intvec_tc0_12)) } > pfls0
  .intvec_tc0_13 0x800F41A0 : { KEEP(*(.intvec_tc0_13)) } > pfls0
  .intvec_tc0_14 0x800F41C0 : { KEEP(*(.intvec_tc0_14)) } > pfls0
  .intvec_tc0_15 0x800F41E0 : { KEEP(*(.intvec_tc0_15)) } > pfls0
  .intvec_tc0_16 0x800F4200 : { KEEP(*(.intvec_tc0_16)) } > pfls0
  .intvec_tc0_17 0x800F4220 : { KEEP(*(.intvec_tc0_17)) } > pfls0
  .intvec_tc0_18 0x800F4240 : { KEEP(*(.intvec_tc0_18)) } > pfls0
  .intvec_tc0_19 0x800F4260 : { KEEP(*(.intvec_tc0_19)) } > pfls0
  .intvec_tc0_20 0x800F4280 : { KEEP(*(.intvec_tc0_20)) } > pfls0
  .intvec_tc0_21 0x800F42A0 : { KEEP(*(.intvec_tc0_21)) } > pfls0
  .intvec_tc0_22 0x800F42C0 : { KEEP(*(.intvec_tc0_22)) } > pfls0
  .intvec_tc0_23 0x800F42E0 : { KEEP(*(.intvec_tc0_23)) } > pfls0
  .intvec_tc0_24 0x800F4300 : { KEEP(*(.intvec_tc0_24)) } > pfls0
  .intvec_tc0_25 0x800F4320 : { KEEP(*(.intvec_tc0_25)) } > pfls0
  .intvec_tc0_26 0x800F4340 : { KEEP(*(.intvec_tc0_26)) } > pfls0
  .intvec_tc0_27 0x800F4360 : { KEEP(*(.intvec_tc0_27)) } > pfls0
  .intvec_tc0_28 0x800F4380 : { KEEP(*(.intvec_tc0_28)) } > pfls0
  .intvec_tc0_29 0x800F43A0 : { KEEP(*(.intvec_tc0_29)) } > pfls0
  .intvec_tc0_30 0x800F43C0 : { KEEP(*(.intvec_tc0_30)) } > pfls0
  .intvec_tc0_31 0x800F43E0 : { KEEP(*(.intvec_tc0_31)) } > pfls0
  .intvec_tc0_32 0x800F4400 : { KEEP(*(.intvec_tc0_32)) } > pfls0
  .intvec_tc0_33 0x800F4420 : { KEEP(*(.intvec_tc0_33)) } > pfls0
  .intvec_tc0_34 0x800F4440 : { KEEP(*(.intvec_tc0_34)) } > pfls0
  .intvec_tc0_35 0x800F4460 : { KEEP(*(.intvec_tc0_35)) } > pfls0
  .intvec_tc0_36 0x800F4480 : { KEEP(*(.intvec_tc0_36)) } > pfls0
  .intvec_tc0_37 0x800F44A0 : { KEEP(*(.intvec_tc0_37)) } > pfls0
  .intvec_tc0_38 0x800F44C0 : { KEEP(*(.intvec_tc0_38)) } > pfls0
  .intvec_tc0_39 0x800F44E0 : { KEEP(*(.intvec_tc0_39)) } > pfls0
  .intvec_tc0_40 0x800F4500 : { KEEP(*(.intvec_tc0_40)) } > pfls0
  .intvec_tc0_41 0x800F4520 : { KEEP(*(.intvec_tc0_41)) } > pfls0
  .intvec_tc0_42 0x800F4540 : { KEEP(*(.intvec_tc0_42)) } > pfls0
  .intvec_tc0_43 0x800F4560 : { KEEP(*(.intvec_tc0_43)) } > pfls0
  .intvec_tc0_44 0x800F4580 : { KEEP(*(.intvec_tc0_44)) } > pfls0
  .intvec_tc0_45 0x800F45A0 : { KEEP(*(.intvec_tc0_45)) } > pfls0
  .intvec_tc0_46 0x800F45C0 : { KEEP(*(.intvec_tc0_46)) } > pfls0
  .intvec_tc0_47 0x800F45E0 : { KEEP(*(.intvec_tc0_47)) } > pfls0
  .intvec_tc0_48 0x800F4600 : { KEEP(*(.intvec_tc0_48)) } > pfls0
  .intvec_tc0_49 0x800F4620 : { KEEP(*(.intvec_tc0_49)) } > pfls0
  .intvec_tc0_50 0x800F4640 : { KEEP(*(.intvec_tc0_50)) } > pfls0
  .intvec_tc0_51 0x800F4660 : { KEEP(*(.intvec_tc0_51)) } > pfls0
  .intvec_tc0_52 0x800F4680 : { KEEP(*(.intvec_tc0_52)) } > pfls0
  .intvec_tc0_53 0x800F46A0 : { KEEP(*(.intvec_tc0_53)) } > pfls0
  .intvec_tc0_54 0x800F46C0 : { KEEP(*(.intvec_tc0_54)) } > pfls0
  .intvec_tc0_55 0x800F46E0 : { KEEP(*(.intvec_tc0_55)) } > pfls0
  .intvec_tc0_56 0x800F4700 : { KEEP(*(.intvec_tc0_56)) } > pfls0
  .intvec_tc0_57 0x800F4720 : { KEEP(*(.intvec_tc0_57)) } > pfls0
  .intvec_tc0_58 0x800F4740 : { KEEP(*(.intvec_tc0_58)) } > pfls0
  .intvec_tc0_59 0x800F4760 : { KEEP(*(.intvec_tc0_59)) } > pfls0
  .intvec_tc0_60 0x800F4780 : { KEEP(*(.intvec_tc0_60)) } > pfls0
  .intvec_tc0_61 0x800F47A0 : { KEEP(*(.intvec_tc0_61)) } > pfls0
  .intvec_tc0_62 0x800F47C0 : { KEEP(*(.intvec_tc0_62)) } > pfls0
  .intvec_tc0_63 0x800F47E0 : { KEEP(*(.intvec_tc0_63)) } > pfls0
  .intvec_tc0_64 0x800F4800 : { KEEP(*(.intvec_tc0_64)) } > pfls0
  .intvec_tc0_65 0x800F4820 : { KEEP(*(.intvec_tc0_65)) } > pfls0
  .intvec_tc0_66 0x800F4840 : { KEEP(*(.intvec_tc0_66)) } > pfls0
  .intvec_tc0_67 0x800F4860 : { KEEP(*(.intvec_tc0_67)) } > pfls0
  .intvec_tc0_68 0x800F4880 : { KEEP(*(.intvec_tc0_68)) } > pfls0
  .intvec_tc0_69 0x800F48A0 : { KEEP(*(.intvec_tc0_69)) } > pfls0
  .intvec_tc0_70 0x800F48C0 : { KEEP(*(.intvec_tc0_70)) } > pfls0
  .intvec_tc0_71 0x800F48E0 : { KEEP(*(.intvec_tc0_71)) } > pfls0
  .intvec_tc0_72 0x800F4900 : { KEEP(*(.intvec_tc0_72)) } > pfls0
  .intvec_tc0_73 0x800F4920 : { KEEP(*(.intvec_tc0_73)) } > pfls0
  .intvec_tc0_74 0x800F4940 : { KEEP(*(.intvec_tc0_74)) } > pfls0
  .intvec_tc0_75 0x800F4960 : { KEEP(*(.intvec_tc0_75)) } > pfls0
  .intvec_tc0_76 0x800F4980 : { KEEP(*(.intvec_tc0_76)) } > pfls0
  .intvec_tc0_77 0x800F49A0 : { KEEP(*(.intvec_tc0_77)) } > pfls0
  .intvec_tc0_78 0x800F49C0 : { KEEP(*(.intvec_tc0_78)) } > pfls0
  .intvec_tc0_79 0x800F49E0 : { KEEP(*(.intvec_tc0_79)) } > pfls0
  .intvec_tc0_80 0x800F4A00 : { KEEP(*(.intvec_tc0_80)) } > pfls0
  .intvec_tc0_81 0x800F4A20 : { KEEP(*(.intvec_tc0_81)) } > pfls0
  .intvec_tc0_82 0x800F4A40 : { KEEP(*(.intvec_tc0_82)) } > pfls0
  .intvec_tc0_83 0x800F4A60 : { KEEP(*(.intvec_tc0_83)) } > pfls0
  .intvec_tc0_84 0x800F4A80 : { KEEP(*(.intvec_tc0_84)) } > pfls0
  .intvec_tc0_85 0x800F4AA0 : { KEEP(*(.intvec_tc0_85)) } > pfls0
  .intvec_tc0_86 0x800F4AC0 : { KEEP(*(.intvec_tc0_86)) } > pfls0
  .intvec_tc0_87 0x800F4AE0 : { KEEP(*(.intvec_tc0_87)) } > pfls0
  .intvec_tc0_88 0x800F4B00 : { KEEP(*(.intvec_tc0_88)) } > pfls0
  .intvec_tc0_89 0x800F4B20 : { KEEP(*(.intvec_tc0_89)) } > pfls0
  .intvec_tc0_90 0x800F4B40 : { KEEP(*(.intvec_tc0_90)) } > pfls0
  .intvec_tc0_91 0x800F4B60 : { KEEP(*(.intvec_tc0_91)) } > pfls0
  .intvec_tc0_92 0x800F4B80 : { KEEP(*(.intvec_tc0_92)) } > pfls0
  .intvec_tc0_93 0x800F4BA0 : { KEEP(*(.intvec_tc0_93)) } > pfls0
  .intvec_tc0_94 0x800F4BC0 : { KEEP(*(.intvec_tc0_94)) } > pfls0
  .intvec_tc0_95 0x800F4BE0 : { KEEP(*(.intvec_tc0_95)) } > pfls0
  .intvec_tc0_96 0x800F4C00 : { KEEP(*(.intvec_tc0_96)) } > pfls0
  .intvec_tc0_97 0x800F4C20 : { KEEP(*(.intvec_tc0_97)) } > pfls0
  .intvec_tc0_98 0x800F4C40 : { KEEP(*(.intvec_tc0_98)) } > pfls0
  .intvec_tc0_99 0x800F4C60 : { KEEP(*(.intvec_tc0_99)) } > pfls0
  .intvec_tc0_100 0x800F4C80 : { KEEP(*(.intvec_tc0_100)) } > pfls0
  .intvec_tc0_101 0x800F4CA0 : { KEEP(*(.intvec_tc0_101)) } > pfls0
  .intvec_tc0_102 0x800F4CC0 : { KEEP(*(.intvec_tc0_102)) } > pfls0
  .intvec_tc0_103 0x800F4CE0 : { KEEP(*(.intvec_tc0_103)) } > pfls0
  .intvec_tc0_104 0x800F4D00 : { KEEP(*(.intvec_tc0_104)) } > pfls0
  .intvec_tc0_105 0x800F4D20 : { KEEP(*(.intvec_tc0_105)) } > pfls0
  .intvec_tc0_106 0x800F4D40 : { KEEP(*(.intvec_tc0_106)) } > pfls0
  .intvec_tc0_107 0x800F4D60 : { KEEP(*(.intvec_tc0_107)) } > pfls0
  .intvec_tc0_108 0x800F4D80 : { KEEP(*(.intvec_tc0_108)) } > pfls0
  .intvec_tc0_109 0x800F4DA0 : { KEEP(*(.intvec_tc0_109)) } > pfls0
  .intvec_tc0_110 0x800F4DC0 : { KEEP(*(.intvec_tc0_110)) } > pfls0
  .intvec_tc0_111 0x800F4DE0 : { KEEP(*(.intvec_tc0_111)) } > pfls0
  .intvec_tc0_112 0x800F4E00 : { KEEP(*(.intvec_tc0_112)) } > pfls0
  .intvec_tc0_113 0x800F4E20 : { KEEP(*(.intvec_tc0_113)) } > pfls0
  .intvec_tc0_114 0x800F4E40 : { KEEP(*(.intvec_tc0_114)) } > pfls0
  .intvec_tc0_115 0x800F4E60 : { KEEP(*(.intvec_tc0_115)) } > pfls0
  .intvec_tc0_116 0x800F4E80 : { KEEP(*(.intvec_tc0_116)) } > pfls0
  .intvec_tc0_117 0x800F4EA0 : { KEEP(*(.intvec_tc0_117)) } > pfls0
  .intvec_tc0_118 0x800F4EC0 : { KEEP(*(.intvec_tc0_118)) } > pfls0
  .intvec_tc0_119 0x800F4EE0 : { KEEP(*(.intvec_tc0_119)) } > pfls0
  .intvec_tc0_120 0x800F4F00 : { KEEP(*(.intvec_tc0_120)) } > pfls0
  .intvec_tc0_121 0x800F4F20 : { KEEP(*(.intvec_tc0_121)) } > pfls0
  .intvec_tc0_122 0x800F4F40 : { KEEP(*(.intvec_tc0_122)) } > pfls0
  .intvec_tc0_123 0x800F4F60 : { KEEP(*(.intvec_tc0_123)) } > pfls0
  .intvec_tc0_124 0x800F4F80 : { KEEP(*(.intvec_tc0_124)) } > pfls0
  .intvec_tc0_125 0x800F4FA0 : { KEEP(*(.intvec_tc0_125)) } > pfls0
  .intvec_tc0_126 0x800F4FC0 : { KEEP(*(.intvec_tc0_126)) } > pfls0
  .intvec_tc0_127 0x800F4FE0 : { KEEP(*(.intvec_tc0_127)) } > pfls0
  .intvec_tc0_128 0x800F5000 : { KEEP(*(.intvec_tc0_128)) } > pfls0
  .intvec_tc0_129 0x800F5020 : { KEEP(*(.intvec_tc0_129)) } > pfls0
  .intvec_tc0_130 0x800F5040 : { KEEP(*(.intvec_tc0_130)) } > pfls0
  .intvec_tc0_131 0x800F5060 : { KEEP(*(.intvec_tc0_131)) } > pfls0
  .intvec_tc0_132 0x800F5080 : { KEEP(*(.intvec_tc0_132)) } > pfls0
  .intvec_tc0_133 0x800F50A0 : { KEEP(*(.intvec_tc0_133)) } > pfls0
  .intvec_tc0_134 0x800F50C0 : { KEEP(*(.intvec_tc0_134)) } > pfls0
  .intvec_tc0_135 0x800F50E0 : { KEEP(*(.intvec_tc0_135)) } > pfls0
  .intvec_tc0_136 0x800F5100 : { KEEP(*(.intvec_tc0_136)) } > pfls0
  .intvec_tc0_137 0x800F5120 : { KEEP(*(.intvec_tc0_137)) } > pfls0
  .intvec_tc0_138 0x800F5140 : { KEEP(*(.intvec_tc0_138)) } > pfls0
  .intvec_tc0_139 0x800F5160 : { KEEP(*(.intvec_tc0_139)) } > pfls0
  .intvec_tc0_140 0x800F5180 : { KEEP(*(.intvec_tc0_140)) } > pfls0
  .intvec_tc0_141 0x800F51A0 : { KEEP(*(.intvec_tc0_141)) } > pfls0
  .intvec_tc0_142 0x800F51C0 : { KEEP(*(.intvec_tc0_142)) } > pfls0
  .intvec_tc0_143 0x800F51E0 : { KEEP(*(.intvec_tc0_143)) } > pfls0
  .intvec_tc0_144 0x800F5200 : { KEEP(*(.intvec_tc0_144)) } > pfls0
  .intvec_tc0_145 0x800F5220 : { KEEP(*(.intvec_tc0_145)) } > pfls0
  .intvec_tc0_146 0x800F5240 : { KEEP(*(.intvec_tc0_146)) } > pfls0
  .intvec_tc0_147 0x800F5260 : { KEEP(*(.intvec_tc0_147)) } > pfls0
  .intvec_tc0_148 0x800F5280 : { KEEP(*(.intvec_tc0_148)) } > pfls0
  .intvec_tc0_149 0x800F52A0 : { KEEP(*(.intvec_tc0_149)) } > pfls0
  .intvec_tc0_150 0x800F52C0 : { KEEP(*(.intvec_tc0_150)) } > pfls0
  .intvec_tc0_151 0x800F52E0 : { KEEP(*(.intvec_tc0_151)) } > pfls0
  .intvec_tc0_152 0x800F5300 : { KEEP(*(.intvec_tc0_152)) } > pfls0
  .intvec_tc0_153 0x800F5320 : { KEEP(*(.intvec_tc0_153)) } > pfls0
  .intvec_tc0_154 0x800F5340 : { KEEP(*(.intvec_tc0_154)) } > pfls0
  .intvec_tc0_155 0x800F5360 : { KEEP(*(.intvec_tc0_155)) } > pfls0
  .intvec_tc0_156 0x800F5380 : { KEEP(*(.intvec_tc0_156)) } > pfls0
  .intvec_tc0_157 0x800F53A0 : { KEEP(*(.intvec_tc0_157)) } > pfls0
  .intvec_tc0_158 0x800F53C0 : { KEEP(*(.intvec_tc0_158)) } > pfls0
  .intvec_tc0_159 0x800F53E0 : { KEEP(*(.intvec_tc0_159)) } > pfls0
  .intvec_tc0_160 0x800F5400 : { KEEP(*(.intvec_tc0_160)) } > pfls0
  .intvec_tc0_161 0x800F5420 : { KEEP(*(.intvec_tc0_161)) } > pfls0
  .intvec_tc0_162 0x800F5440 : { KEEP(*(.intvec_tc0_162)) } > pfls0
  .intvec_tc0_163 0x800F5460 : { KEEP(*(.intvec_tc0_163)) } > pfls0
  .intvec_tc0_164 0x800F5480 : { KEEP(*(.intvec_tc0_164)) } > pfls0
  .intvec_tc0_165 0x800F54A0 : { KEEP(*(.intvec_tc0_165)) } > pfls0
  .intvec_tc0_166 0x800F54C0 : { KEEP(*(.intvec_tc0_166)) } > pfls0
  .intvec_tc0_167 0x800F54E0 : { KEEP(*(.intvec_tc0_167)) } > pfls0
  .intvec_tc0_168 0x800F5500 : { KEEP(*(.intvec_tc0_168)) } > pfls0
  .intvec_tc0_169 0x800F5520 : { KEEP(*(.intvec_tc0_169)) } > pfls0
  .intvec_tc0_170 0x800F5540 : { KEEP(*(.intvec_tc0_170)) } > pfls0
  .intvec_tc0_171 0x800F5560 : { KEEP(*(.intvec_tc0_171)) } > pfls0
  .intvec_tc0_172 0x800F5580 : { KEEP(*(.intvec_tc0_172)) } > pfls0
  .intvec_tc0_173 0x800F55A0 : { KEEP(*(.intvec_tc0_173)) } > pfls0
  .intvec_tc0_174 0x800F55C0 : { KEEP(*(.intvec_tc0_174)) } > pfls0
  .intvec_tc0_175 0x800F55E0 : { KEEP(*(.intvec_tc0_175)) } > pfls0
  .intvec_tc0_176 0x800F5600 : { KEEP(*(.intvec_tc0_176)) } > pfls0
  .intvec_tc0_177 0x800F5620 : { KEEP(*(.intvec_tc0_177)) } > pfls0
  .intvec_tc0_178 0x800F5640 : { KEEP(*(.intvec_tc0_178)) } > pfls0
  .intvec_tc0_179 0x800F5660 : { KEEP(*(.intvec_tc0_179)) } > pfls0
  .intvec_tc0_180 0x800F5680 : { KEEP(*(.intvec_tc0_180)) } > pfls0
  .intvec_tc0_181 0x800F56A0 : { KEEP(*(.intvec_tc0_181)) } > pfls0
  .intvec_tc0_182 0x800F56C0 : { KEEP(*(.intvec_tc0_182)) } > pfls0
  .intvec_tc0_183 0x800F56E0 : { KEEP(*(.intvec_tc0_183)) } > pfls0
  .intvec_tc0_184 0x800F5700 : { KEEP(*(.intvec_tc0_184)) } > pfls0
  .intvec_tc0_185 0x800F5720 : { KEEP(*(.intvec_tc0_185)) } > pfls0
  .intvec_tc0_186 0x800F5740 : { KEEP(*(.intvec_tc0_186)) } > pfls0
  .intvec_tc0_187 0x800F5760 : { KEEP(*(.intvec_tc0_187)) } > pfls0
  .intvec_tc0_188 0x800F5780 : { KEEP(*(.intvec_tc0_188)) } > pfls0
  .intvec_tc0_189 0x800F57A0 : { KEEP(*(.intvec_tc0_189)) } > pfls0
  .intvec_tc0_190 0x800F57C0 : { KEEP(*(.intvec_tc0_190)) } > pfls0
  .intvec_tc0_191 0x800F57E0 : { KEEP(*(.intvec_tc0_191)) } > pfls0
  .intvec_tc0_192 0x800F5800 : { KEEP(*(.intvec_tc0_192)) } > pfls0
  .intvec_tc0_193 0x800F5820 : { KEEP(*(.intvec_tc0_193)) } > pfls0
  .intvec_tc0_194 0x800F5840 : { KEEP(*(.intvec_tc0_194)) } > pfls0
  .intvec_tc0_195 0x800F5860 : { KEEP(*(.intvec_tc0_195)) } > pfls0
  .intvec_tc0_196 0x800F5880 : { KEEP(*(.intvec_tc0_196)) } > pfls0
  .intvec_tc0_197 0x800F58A0 : { KEEP(*(.intvec_tc0_197)) } > pfls0
  .intvec_tc0_198 0x800F58C0 : { KEEP(*(.intvec_tc0_198)) } > pfls0
  .intvec_tc0_199 0x800F58E0 : { KEEP(*(.intvec_tc0_199)) } > pfls0
  .intvec_tc0_200 0x800F5900 : { KEEP(*(.intvec_tc0_200)) } > pfls0
  .intvec_tc0_201 0x800F5920 : { KEEP(*(.intvec_tc0_201)) } > pfls0
  .intvec_tc0_202 0x800F5940 : { KEEP(*(.intvec_tc0_202)) } > pfls0
  .intvec_tc0_203 0x800F5960 : { KEEP(*(.intvec_tc0_203)) } > pfls0
  .intvec_tc0_204 0x800F5980 : { KEEP(*(.intvec_tc0_204)) } > pfls0
  .intvec_tc0_205 0x800F59A0 : { KEEP(*(.intvec_tc0_205)) } > pfls0
  .intvec_tc0_206 0x800F59C0 : { KEEP(*(.intvec_tc0_206)) } > pfls0
  .intvec_tc0_207 0x800F59E0 : { KEEP(*(.intvec_tc0_207)) } > pfls0
  .intvec_tc0_208 0x800F5A00 : { KEEP(*(.intvec_tc0_208)) } > pfls0
  .intvec_tc0_209 0x800F5A20 : { KEEP(*(.intvec_tc0_209)) } > pfls0
  .intvec_tc0_210 0x800F5A40 : { KEEP(*(.intvec_tc0_210)) } > pfls0
  .intvec_tc0_211 0x800F5A60 : { KEEP(*(.intvec_tc0_211)) } > pfls0
  .intvec_tc0_212 0x800F5A80 : { KEEP(*(.intvec_tc0_212)) } > pfls0
  .intvec_tc0_213 0x800F5AA0 : { KEEP(*(.intvec_tc0_213)) } > pfls0
  .intvec_tc0_214 0x800F5AC0 : { KEEP(*(.intvec_tc0_214)) } > pfls0
  .intvec_tc0_215 0x800F5AE0 : { KEEP(*(.intvec_tc0_215)) } > pfls0
  .intvec_tc0_216 0x800F5B00 : { KEEP(*(.intvec_tc0_216)) } > pfls0
  .intvec_tc0_217 0x800F5B20 : { KEEP(*(.intvec_tc0_217)) } > pfls0
  .intvec_tc0_218 0x800F5B40 : { KEEP(*(.intvec_tc0_218)) } > pfls0
  .intvec_tc0_219 0x800F5B60 : { KEEP(*(.intvec_tc0_219)) } > pfls0
  .intvec_tc0_220 0x800F5B80 : { KEEP(*(.intvec_tc0_220)) } > pfls0
  .intvec_tc0_221 0x800F5BA0 : { KEEP(*(.intvec_tc0_221)) } > pfls0
  .intvec_tc0_222 0x800F5BC0 : { KEEP(*(.intvec_tc0_222)) } > pfls0
  .intvec_tc0_223 0x800F5BE0 : { KEEP(*(.intvec_tc0_223)) } > pfls0
  .intvec_tc0_224 0x800F5C00 : { KEEP(*(.intvec_tc0_224)) } > pfls0
  .intvec_tc0_225 0x800F5C20 : { KEEP(*(.intvec_tc0_225)) } > pfls0
  .intvec_tc0_226 0x800F5C40 : { KEEP(*(.intvec_tc0_226)) } > pfls0
  .intvec_tc0_227 0x800F5C60 : { KEEP(*(.intvec_tc0_227)) } > pfls0
  .intvec_tc0_228 0x800F5C80 : { KEEP(*(.intvec_tc0_228)) } > pfls0
  .intvec_tc0_229 0x800F5CA0 : { KEEP(*(.intvec_tc0_229)) } > pfls0
  .intvec_tc0_230 0x800F5CC0 : { KEEP(*(.intvec_tc0_230)) } > pfls0
  .intvec_tc0_231 0x800F5CE0 : { KEEP(*(.intvec_tc0_231)) } > pfls0
  .intvec_tc0_232 0x800F5D00 : { KEEP(*(.intvec_tc0_232)) } > pfls0
  .intvec_tc0_233 0x800F5D20 : { KEEP(*(.intvec_tc0_233)) } > pfls0
  .intvec_tc0_234 0x800F5D40 : { KEEP(*(.intvec_tc0_234)) } > pfls0
  .intvec_tc0_235 0x800F5D60 : { KEEP(*(.intvec_tc0_235)) } > pfls0
  .intvec_tc0_236 0x800F5D80 : { KEEP(*(.intvec_tc0_236)) } > pfls0
  .intvec_tc0_237 0x800F5DA0 : { KEEP(*(.intvec_tc0_237)) } > pfls0
  .intvec_tc0_238 0x800F5DC0 : { KEEP(*(.intvec_tc0_238)) } > pfls0
  .intvec_tc0_239 0x800F5DE0 : { KEEP(*(.intvec_tc0_239)) } > pfls0
  .intvec_tc0_240 0x800F5E00 : { KEEP(*(.intvec_tc0_240)) } > pfls0
  .intvec_tc0_241 0x800F5E20 : { KEEP(*(.intvec_tc0_241)) } > pfls0
  .intvec_tc0_242 0x800F5E40 : { KEEP(*(.intvec_tc0_242)) } > pfls0
  .intvec_tc0_243 0x800F5E60 : { KEEP(*(.intvec_tc0_243)) } > pfls0
  .intvec_tc0_244 0x800F5E80 : { KEEP(*(.intvec_tc0_244)) } > pfls0
  .intvec_tc0_245 0x800F5EA0 : { KEEP(*(.intvec_tc0_245)) } > pfls0
  .intvec_tc0_246 0x800F5EC0 : { KEEP(*(.intvec_tc0_246)) } > pfls0
  .intvec_tc0_247 0x800F5EE0 : { KEEP(*(.intvec_tc0_247)) } > pfls0
  .intvec_tc0_248 0x800F5F00 : { KEEP(*(.intvec_tc0_248)) } > pfls0
  .intvec_tc0_249 0x800F5F20 : { KEEP(*(.intvec_tc0_249)) } > pfls0
  .intvec_tc0_250 0x800F5F40 : { KEEP(*(.intvec_tc0_250)) } > pfls0
  .intvec_tc0_251 0x800F5F60 : { KEEP(*(.intvec_tc0_251)) } > pfls0
  .intvec_tc0_252 0x800F5F80 : { KEEP(*(.intvec_tc0_252)) } > pfls0
  .intvec_tc0_253 0x800F5FA0 : { KEEP(*(.intvec_tc0_253)) } > pfls0
  .intvec_tc0_254 0x800F5FC0 : { KEEP(*(.intvec_tc0_254)) } > pfls0
  .intvec_tc0_255 0x800F5FE0 : { KEEP(*(.intvec_tc0_255)) } > pfls0

  /* Code + read-only data: after BMHD_1 (0x80020000..0x8002001F) and below interrupt table */
  .text 0x80020020 :
  {
    *(.text)
    *(.text.*)
    *(.callinfo)
    *(.callinfo.*)
    *(.rodata)
    *(.rodata.*)
  } > pfls0

  /* Initialized data: VMA in DSRAM1 (default host CPU1), LMA in PFlash0 */
  .data :
  {
    __data_start = .;
    *(.data)
    *(.data.*)
    *(.sdata)
    *(.sdata.*)
    *(.zdata)
    *(.zdata.*)
    *(.ldata)
    *(.ldata.*)
    __data_end = .;
  } > dsram1_data AT > pfls0

  /* Zero-initialized data in DSRAM1 */
  .bss (NOLOAD) :
  {
    __bss_start = .;
    *(.bss)
    *(.bss.*)
    *(.sbss)
    *(.sbss.*)
    *(.zbss)
    *(.zbss.*)
    *(COMMON)
    __bss_end = .;
  } > dsram1_data

  /* C runtime copy/clear tables used by iLLD Ifx_C_Init (GNU) */
  .c_tables :
  {
    __clear_table = .;
    LONG(ADDR(.bss));
    LONG(SIZEOF(.bss));
    LONG(0xFFFFFFFF);
    LONG(0xFFFFFFFF);
    __copy_table = .;
    LONG(LOADADDR(.data));
    LONG(ADDR(.data));
    LONG(SIZEOF(.data));
    LONG(0xFFFFFFFF);
    LONG(0xFFFFFFFF);
    LONG(0xFFFFFFFF);
  } > pfls0

  /DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) }
}

/* Fixed addresses / linker symbols expected by iLLD CStart0/CStart1 (TC26B) */
_lc_u_int_tab = 0x800F4000;
__INTTAB_CPU0 = 0x800F4000;
__INTTAB_CPU1 = 0x800F4000;
__TRAPTAB_CPU0 = 0x80000100;
__TRAPTAB_CPU1 = 0x800F6000;

/* CPU0 stacks / CSA in DSRAM0 (72K top): USTACK 2K, ISTACK 1K, CSA 8K */
__USTACK0 = 0x70000000 + 0xEE00 + 0x800;
__ISTACK0 = 0x70000000 + 0xF700 + 0x400;
__CSA0 = 0x70000000 + 0xFC00;
__CSA0_END = 0x70000000 + 0x11C00;
/* CPU1 stacks / CSA in DSRAM1 (120K top) */
__USTACK1 = 0x60000000 + 0x1AE00 + 0x800;
__ISTACK1 = 0x60000000 + 0x1B700 + 0x400;
__CSA1 = 0x60000000 + 0x1BC00;
__CSA1_END = 0x60000000 + 0x1DC00;

/* Small-data base registers (unused with default small-data settings; valid addresses) */
__A0_MEM = 0x60008000;
__A1_MEM = 0x80028000;
__A8_MEM = 0x80028000;
__A9_MEM = 0;
_SMALL_DATA_ = __A0_MEM;
_LITERAL_DATA_ = __A1_MEM;
_A8_DATA_ = __A8_MEM;
_A9_DATA_ = 0;

/* newlib heap (2K, between data and CPU1 user stack) */
__HEAP = 0x6001A600;
__HEAP_END = 0x6001AE00;
