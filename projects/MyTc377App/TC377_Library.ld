/*
 * TC377 GNU ld linker script for Seekfree TC377 Library (GCC port).
 * Address layout mirrors Lcf_Tasking_Tricore_Tc.lsl:
 *   PFlash0 0x80000000..0x802FFFFF, PFlash1 0x80300000..0x805FFFFF
 *   reset _START at flash offset 0 (CPU fetches via 0xA0000000 non-cached alias)
 *   DSRAM0 0x70000000 (240K), DSRAM1 0x60000000 (240K), DSRAM2 0x50000000 (96K)
 *   UCB/BMHD at 0xAF400000
 */
OUTPUT_FORMAT("elf32-tricore")
OUTPUT_ARCH(tricore)
ENTRY(_START)

MEMORY
{
  pfls0        (rx) : ORIGIN = 0x80000000, LENGTH = 0x300000
  pfls1        (rx) : ORIGIN = 0x80300000, LENGTH = 0x300000
  dsram0_data  (rw) : ORIGIN = 0x70000000, LENGTH = 0x37E00
  ucb          (r)  : ORIGIN = 0xAF400000, LENGTH = 0x6000
}

SECTIONS
{
  /* Reset vector stub: linked at cached PFlash0 base; CPU starts at non-cached 0xA0000000 alias */
  .start 0x80000000 : { KEEP(*(.start)) } > pfls0

  /* Trap vector tables (0x100 bytes each, zero filled) */
  .trapvec0 0x80000100 : { KEEP(*(.trapvec0)) } > pfls0
  .trapvec1 0x80300000 : { KEEP(*(.trapvec1)) } > pfls1
  .trapvec2 0x80300100 : { KEEP(*(.trapvec2)) } > pfls1

  /* CPU1 / CPU2 entry stubs (non-cached aliases used via __START1/__START2) */
  .start_cpu1 0x80300200 : { KEEP(*(.start_cpu1)) } > pfls1
  .start_cpu2 0x80300220 : { KEEP(*(.start_cpu2)) } > pfls1

  /* Interrupt vector table CPU0: 256 slots x 32 bytes (priority = slot index) */
  .intvec_tc0_0 0x802FE000 : { KEEP(*(.intvec_tc0_0)) } > pfls0
  .intvec_tc0_1 0x802FE020 : { KEEP(*(.intvec_tc0_1)) } > pfls0
  .intvec_tc0_2 0x802FE040 : { KEEP(*(.intvec_tc0_2)) } > pfls0
  .intvec_tc0_3 0x802FE060 : { KEEP(*(.intvec_tc0_3)) } > pfls0
  .intvec_tc0_4 0x802FE080 : { KEEP(*(.intvec_tc0_4)) } > pfls0
  .intvec_tc0_5 0x802FE0A0 : { KEEP(*(.intvec_tc0_5)) } > pfls0
  .intvec_tc0_6 0x802FE0C0 : { KEEP(*(.intvec_tc0_6)) } > pfls0
  .intvec_tc0_7 0x802FE0E0 : { KEEP(*(.intvec_tc0_7)) } > pfls0
  .intvec_tc0_8 0x802FE100 : { KEEP(*(.intvec_tc0_8)) } > pfls0
  .intvec_tc0_9 0x802FE120 : { KEEP(*(.intvec_tc0_9)) } > pfls0
  .intvec_tc0_10 0x802FE140 : { KEEP(*(.intvec_tc0_10)) } > pfls0
  .intvec_tc0_11 0x802FE160 : { KEEP(*(.intvec_tc0_11)) } > pfls0
  .intvec_tc0_12 0x802FE180 : { KEEP(*(.intvec_tc0_12)) } > pfls0
  .intvec_tc0_13 0x802FE1A0 : { KEEP(*(.intvec_tc0_13)) } > pfls0
  .intvec_tc0_14 0x802FE1C0 : { KEEP(*(.intvec_tc0_14)) } > pfls0
  .intvec_tc0_15 0x802FE1E0 : { KEEP(*(.intvec_tc0_15)) } > pfls0
  .intvec_tc0_16 0x802FE200 : { KEEP(*(.intvec_tc0_16)) } > pfls0
  .intvec_tc0_17 0x802FE220 : { KEEP(*(.intvec_tc0_17)) } > pfls0
  .intvec_tc0_18 0x802FE240 : { KEEP(*(.intvec_tc0_18)) } > pfls0
  .intvec_tc0_19 0x802FE260 : { KEEP(*(.intvec_tc0_19)) } > pfls0
  .intvec_tc0_20 0x802FE280 : { KEEP(*(.intvec_tc0_20)) } > pfls0
  .intvec_tc0_21 0x802FE2A0 : { KEEP(*(.intvec_tc0_21)) } > pfls0
  .intvec_tc0_22 0x802FE2C0 : { KEEP(*(.intvec_tc0_22)) } > pfls0
  .intvec_tc0_23 0x802FE2E0 : { KEEP(*(.intvec_tc0_23)) } > pfls0
  .intvec_tc0_24 0x802FE300 : { KEEP(*(.intvec_tc0_24)) } > pfls0
  .intvec_tc0_25 0x802FE320 : { KEEP(*(.intvec_tc0_25)) } > pfls0
  .intvec_tc0_26 0x802FE340 : { KEEP(*(.intvec_tc0_26)) } > pfls0
  .intvec_tc0_27 0x802FE360 : { KEEP(*(.intvec_tc0_27)) } > pfls0
  .intvec_tc0_28 0x802FE380 : { KEEP(*(.intvec_tc0_28)) } > pfls0
  .intvec_tc0_29 0x802FE3A0 : { KEEP(*(.intvec_tc0_29)) } > pfls0
  .intvec_tc0_30 0x802FE3C0 : { KEEP(*(.intvec_tc0_30)) } > pfls0
  .intvec_tc0_31 0x802FE3E0 : { KEEP(*(.intvec_tc0_31)) } > pfls0
  .intvec_tc0_32 0x802FE400 : { KEEP(*(.intvec_tc0_32)) } > pfls0
  .intvec_tc0_33 0x802FE420 : { KEEP(*(.intvec_tc0_33)) } > pfls0
  .intvec_tc0_34 0x802FE440 : { KEEP(*(.intvec_tc0_34)) } > pfls0
  .intvec_tc0_35 0x802FE460 : { KEEP(*(.intvec_tc0_35)) } > pfls0
  .intvec_tc0_36 0x802FE480 : { KEEP(*(.intvec_tc0_36)) } > pfls0
  .intvec_tc0_37 0x802FE4A0 : { KEEP(*(.intvec_tc0_37)) } > pfls0
  .intvec_tc0_38 0x802FE4C0 : { KEEP(*(.intvec_tc0_38)) } > pfls0
  .intvec_tc0_39 0x802FE4E0 : { KEEP(*(.intvec_tc0_39)) } > pfls0
  .intvec_tc0_40 0x802FE500 : { KEEP(*(.intvec_tc0_40)) } > pfls0
  .intvec_tc0_41 0x802FE520 : { KEEP(*(.intvec_tc0_41)) } > pfls0
  .intvec_tc0_42 0x802FE540 : { KEEP(*(.intvec_tc0_42)) } > pfls0
  .intvec_tc0_43 0x802FE560 : { KEEP(*(.intvec_tc0_43)) } > pfls0
  .intvec_tc0_44 0x802FE580 : { KEEP(*(.intvec_tc0_44)) } > pfls0
  .intvec_tc0_45 0x802FE5A0 : { KEEP(*(.intvec_tc0_45)) } > pfls0
  .intvec_tc0_46 0x802FE5C0 : { KEEP(*(.intvec_tc0_46)) } > pfls0
  .intvec_tc0_47 0x802FE5E0 : { KEEP(*(.intvec_tc0_47)) } > pfls0
  .intvec_tc0_48 0x802FE600 : { KEEP(*(.intvec_tc0_48)) } > pfls0
  .intvec_tc0_49 0x802FE620 : { KEEP(*(.intvec_tc0_49)) } > pfls0
  .intvec_tc0_50 0x802FE640 : { KEEP(*(.intvec_tc0_50)) } > pfls0
  .intvec_tc0_51 0x802FE660 : { KEEP(*(.intvec_tc0_51)) } > pfls0
  .intvec_tc0_52 0x802FE680 : { KEEP(*(.intvec_tc0_52)) } > pfls0
  .intvec_tc0_53 0x802FE6A0 : { KEEP(*(.intvec_tc0_53)) } > pfls0
  .intvec_tc0_54 0x802FE6C0 : { KEEP(*(.intvec_tc0_54)) } > pfls0
  .intvec_tc0_55 0x802FE6E0 : { KEEP(*(.intvec_tc0_55)) } > pfls0
  .intvec_tc0_56 0x802FE700 : { KEEP(*(.intvec_tc0_56)) } > pfls0
  .intvec_tc0_57 0x802FE720 : { KEEP(*(.intvec_tc0_57)) } > pfls0
  .intvec_tc0_58 0x802FE740 : { KEEP(*(.intvec_tc0_58)) } > pfls0
  .intvec_tc0_59 0x802FE760 : { KEEP(*(.intvec_tc0_59)) } > pfls0
  .intvec_tc0_60 0x802FE780 : { KEEP(*(.intvec_tc0_60)) } > pfls0
  .intvec_tc0_61 0x802FE7A0 : { KEEP(*(.intvec_tc0_61)) } > pfls0
  .intvec_tc0_62 0x802FE7C0 : { KEEP(*(.intvec_tc0_62)) } > pfls0
  .intvec_tc0_63 0x802FE7E0 : { KEEP(*(.intvec_tc0_63)) } > pfls0
  .intvec_tc0_64 0x802FE800 : { KEEP(*(.intvec_tc0_64)) } > pfls0
  .intvec_tc0_65 0x802FE820 : { KEEP(*(.intvec_tc0_65)) } > pfls0
  .intvec_tc0_66 0x802FE840 : { KEEP(*(.intvec_tc0_66)) } > pfls0
  .intvec_tc0_67 0x802FE860 : { KEEP(*(.intvec_tc0_67)) } > pfls0
  .intvec_tc0_68 0x802FE880 : { KEEP(*(.intvec_tc0_68)) } > pfls0
  .intvec_tc0_69 0x802FE8A0 : { KEEP(*(.intvec_tc0_69)) } > pfls0
  .intvec_tc0_70 0x802FE8C0 : { KEEP(*(.intvec_tc0_70)) } > pfls0
  .intvec_tc0_71 0x802FE8E0 : { KEEP(*(.intvec_tc0_71)) } > pfls0
  .intvec_tc0_72 0x802FE900 : { KEEP(*(.intvec_tc0_72)) } > pfls0
  .intvec_tc0_73 0x802FE920 : { KEEP(*(.intvec_tc0_73)) } > pfls0
  .intvec_tc0_74 0x802FE940 : { KEEP(*(.intvec_tc0_74)) } > pfls0
  .intvec_tc0_75 0x802FE960 : { KEEP(*(.intvec_tc0_75)) } > pfls0
  .intvec_tc0_76 0x802FE980 : { KEEP(*(.intvec_tc0_76)) } > pfls0
  .intvec_tc0_77 0x802FE9A0 : { KEEP(*(.intvec_tc0_77)) } > pfls0
  .intvec_tc0_78 0x802FE9C0 : { KEEP(*(.intvec_tc0_78)) } > pfls0
  .intvec_tc0_79 0x802FE9E0 : { KEEP(*(.intvec_tc0_79)) } > pfls0
  .intvec_tc0_80 0x802FEA00 : { KEEP(*(.intvec_tc0_80)) } > pfls0
  .intvec_tc0_81 0x802FEA20 : { KEEP(*(.intvec_tc0_81)) } > pfls0
  .intvec_tc0_82 0x802FEA40 : { KEEP(*(.intvec_tc0_82)) } > pfls0
  .intvec_tc0_83 0x802FEA60 : { KEEP(*(.intvec_tc0_83)) } > pfls0
  .intvec_tc0_84 0x802FEA80 : { KEEP(*(.intvec_tc0_84)) } > pfls0
  .intvec_tc0_85 0x802FEAA0 : { KEEP(*(.intvec_tc0_85)) } > pfls0
  .intvec_tc0_86 0x802FEAC0 : { KEEP(*(.intvec_tc0_86)) } > pfls0
  .intvec_tc0_87 0x802FEAE0 : { KEEP(*(.intvec_tc0_87)) } > pfls0
  .intvec_tc0_88 0x802FEB00 : { KEEP(*(.intvec_tc0_88)) } > pfls0
  .intvec_tc0_89 0x802FEB20 : { KEEP(*(.intvec_tc0_89)) } > pfls0
  .intvec_tc0_90 0x802FEB40 : { KEEP(*(.intvec_tc0_90)) } > pfls0
  .intvec_tc0_91 0x802FEB60 : { KEEP(*(.intvec_tc0_91)) } > pfls0
  .intvec_tc0_92 0x802FEB80 : { KEEP(*(.intvec_tc0_92)) } > pfls0
  .intvec_tc0_93 0x802FEBA0 : { KEEP(*(.intvec_tc0_93)) } > pfls0
  .intvec_tc0_94 0x802FEBC0 : { KEEP(*(.intvec_tc0_94)) } > pfls0
  .intvec_tc0_95 0x802FEBE0 : { KEEP(*(.intvec_tc0_95)) } > pfls0
  .intvec_tc0_96 0x802FEC00 : { KEEP(*(.intvec_tc0_96)) } > pfls0
  .intvec_tc0_97 0x802FEC20 : { KEEP(*(.intvec_tc0_97)) } > pfls0
  .intvec_tc0_98 0x802FEC40 : { KEEP(*(.intvec_tc0_98)) } > pfls0
  .intvec_tc0_99 0x802FEC60 : { KEEP(*(.intvec_tc0_99)) } > pfls0
  .intvec_tc0_100 0x802FEC80 : { KEEP(*(.intvec_tc0_100)) } > pfls0
  .intvec_tc0_101 0x802FECA0 : { KEEP(*(.intvec_tc0_101)) } > pfls0
  .intvec_tc0_102 0x802FECC0 : { KEEP(*(.intvec_tc0_102)) } > pfls0
  .intvec_tc0_103 0x802FECE0 : { KEEP(*(.intvec_tc0_103)) } > pfls0
  .intvec_tc0_104 0x802FED00 : { KEEP(*(.intvec_tc0_104)) } > pfls0
  .intvec_tc0_105 0x802FED20 : { KEEP(*(.intvec_tc0_105)) } > pfls0
  .intvec_tc0_106 0x802FED40 : { KEEP(*(.intvec_tc0_106)) } > pfls0
  .intvec_tc0_107 0x802FED60 : { KEEP(*(.intvec_tc0_107)) } > pfls0
  .intvec_tc0_108 0x802FED80 : { KEEP(*(.intvec_tc0_108)) } > pfls0
  .intvec_tc0_109 0x802FEDA0 : { KEEP(*(.intvec_tc0_109)) } > pfls0
  .intvec_tc0_110 0x802FEDC0 : { KEEP(*(.intvec_tc0_110)) } > pfls0
  .intvec_tc0_111 0x802FEDE0 : { KEEP(*(.intvec_tc0_111)) } > pfls0
  .intvec_tc0_112 0x802FEE00 : { KEEP(*(.intvec_tc0_112)) } > pfls0
  .intvec_tc0_113 0x802FEE20 : { KEEP(*(.intvec_tc0_113)) } > pfls0
  .intvec_tc0_114 0x802FEE40 : { KEEP(*(.intvec_tc0_114)) } > pfls0
  .intvec_tc0_115 0x802FEE60 : { KEEP(*(.intvec_tc0_115)) } > pfls0
  .intvec_tc0_116 0x802FEE80 : { KEEP(*(.intvec_tc0_116)) } > pfls0
  .intvec_tc0_117 0x802FEEA0 : { KEEP(*(.intvec_tc0_117)) } > pfls0
  .intvec_tc0_118 0x802FEEC0 : { KEEP(*(.intvec_tc0_118)) } > pfls0
  .intvec_tc0_119 0x802FEEE0 : { KEEP(*(.intvec_tc0_119)) } > pfls0
  .intvec_tc0_120 0x802FEF00 : { KEEP(*(.intvec_tc0_120)) } > pfls0
  .intvec_tc0_121 0x802FEF20 : { KEEP(*(.intvec_tc0_121)) } > pfls0
  .intvec_tc0_122 0x802FEF40 : { KEEP(*(.intvec_tc0_122)) } > pfls0
  .intvec_tc0_123 0x802FEF60 : { KEEP(*(.intvec_tc0_123)) } > pfls0
  .intvec_tc0_124 0x802FEF80 : { KEEP(*(.intvec_tc0_124)) } > pfls0
  .intvec_tc0_125 0x802FEFA0 : { KEEP(*(.intvec_tc0_125)) } > pfls0
  .intvec_tc0_126 0x802FEFC0 : { KEEP(*(.intvec_tc0_126)) } > pfls0
  .intvec_tc0_127 0x802FEFE0 : { KEEP(*(.intvec_tc0_127)) } > pfls0
  .intvec_tc0_128 0x802FF000 : { KEEP(*(.intvec_tc0_128)) } > pfls0
  .intvec_tc0_129 0x802FF020 : { KEEP(*(.intvec_tc0_129)) } > pfls0
  .intvec_tc0_130 0x802FF040 : { KEEP(*(.intvec_tc0_130)) } > pfls0
  .intvec_tc0_131 0x802FF060 : { KEEP(*(.intvec_tc0_131)) } > pfls0
  .intvec_tc0_132 0x802FF080 : { KEEP(*(.intvec_tc0_132)) } > pfls0
  .intvec_tc0_133 0x802FF0A0 : { KEEP(*(.intvec_tc0_133)) } > pfls0
  .intvec_tc0_134 0x802FF0C0 : { KEEP(*(.intvec_tc0_134)) } > pfls0
  .intvec_tc0_135 0x802FF0E0 : { KEEP(*(.intvec_tc0_135)) } > pfls0
  .intvec_tc0_136 0x802FF100 : { KEEP(*(.intvec_tc0_136)) } > pfls0
  .intvec_tc0_137 0x802FF120 : { KEEP(*(.intvec_tc0_137)) } > pfls0
  .intvec_tc0_138 0x802FF140 : { KEEP(*(.intvec_tc0_138)) } > pfls0
  .intvec_tc0_139 0x802FF160 : { KEEP(*(.intvec_tc0_139)) } > pfls0
  .intvec_tc0_140 0x802FF180 : { KEEP(*(.intvec_tc0_140)) } > pfls0
  .intvec_tc0_141 0x802FF1A0 : { KEEP(*(.intvec_tc0_141)) } > pfls0
  .intvec_tc0_142 0x802FF1C0 : { KEEP(*(.intvec_tc0_142)) } > pfls0
  .intvec_tc0_143 0x802FF1E0 : { KEEP(*(.intvec_tc0_143)) } > pfls0
  .intvec_tc0_144 0x802FF200 : { KEEP(*(.intvec_tc0_144)) } > pfls0
  .intvec_tc0_145 0x802FF220 : { KEEP(*(.intvec_tc0_145)) } > pfls0
  .intvec_tc0_146 0x802FF240 : { KEEP(*(.intvec_tc0_146)) } > pfls0
  .intvec_tc0_147 0x802FF260 : { KEEP(*(.intvec_tc0_147)) } > pfls0
  .intvec_tc0_148 0x802FF280 : { KEEP(*(.intvec_tc0_148)) } > pfls0
  .intvec_tc0_149 0x802FF2A0 : { KEEP(*(.intvec_tc0_149)) } > pfls0
  .intvec_tc0_150 0x802FF2C0 : { KEEP(*(.intvec_tc0_150)) } > pfls0
  .intvec_tc0_151 0x802FF2E0 : { KEEP(*(.intvec_tc0_151)) } > pfls0
  .intvec_tc0_152 0x802FF300 : { KEEP(*(.intvec_tc0_152)) } > pfls0
  .intvec_tc0_153 0x802FF320 : { KEEP(*(.intvec_tc0_153)) } > pfls0
  .intvec_tc0_154 0x802FF340 : { KEEP(*(.intvec_tc0_154)) } > pfls0
  .intvec_tc0_155 0x802FF360 : { KEEP(*(.intvec_tc0_155)) } > pfls0
  .intvec_tc0_156 0x802FF380 : { KEEP(*(.intvec_tc0_156)) } > pfls0
  .intvec_tc0_157 0x802FF3A0 : { KEEP(*(.intvec_tc0_157)) } > pfls0
  .intvec_tc0_158 0x802FF3C0 : { KEEP(*(.intvec_tc0_158)) } > pfls0
  .intvec_tc0_159 0x802FF3E0 : { KEEP(*(.intvec_tc0_159)) } > pfls0
  .intvec_tc0_160 0x802FF400 : { KEEP(*(.intvec_tc0_160)) } > pfls0
  .intvec_tc0_161 0x802FF420 : { KEEP(*(.intvec_tc0_161)) } > pfls0
  .intvec_tc0_162 0x802FF440 : { KEEP(*(.intvec_tc0_162)) } > pfls0
  .intvec_tc0_163 0x802FF460 : { KEEP(*(.intvec_tc0_163)) } > pfls0
  .intvec_tc0_164 0x802FF480 : { KEEP(*(.intvec_tc0_164)) } > pfls0
  .intvec_tc0_165 0x802FF4A0 : { KEEP(*(.intvec_tc0_165)) } > pfls0
  .intvec_tc0_166 0x802FF4C0 : { KEEP(*(.intvec_tc0_166)) } > pfls0
  .intvec_tc0_167 0x802FF4E0 : { KEEP(*(.intvec_tc0_167)) } > pfls0
  .intvec_tc0_168 0x802FF500 : { KEEP(*(.intvec_tc0_168)) } > pfls0
  .intvec_tc0_169 0x802FF520 : { KEEP(*(.intvec_tc0_169)) } > pfls0
  .intvec_tc0_170 0x802FF540 : { KEEP(*(.intvec_tc0_170)) } > pfls0
  .intvec_tc0_171 0x802FF560 : { KEEP(*(.intvec_tc0_171)) } > pfls0
  .intvec_tc0_172 0x802FF580 : { KEEP(*(.intvec_tc0_172)) } > pfls0
  .intvec_tc0_173 0x802FF5A0 : { KEEP(*(.intvec_tc0_173)) } > pfls0
  .intvec_tc0_174 0x802FF5C0 : { KEEP(*(.intvec_tc0_174)) } > pfls0
  .intvec_tc0_175 0x802FF5E0 : { KEEP(*(.intvec_tc0_175)) } > pfls0
  .intvec_tc0_176 0x802FF600 : { KEEP(*(.intvec_tc0_176)) } > pfls0
  .intvec_tc0_177 0x802FF620 : { KEEP(*(.intvec_tc0_177)) } > pfls0
  .intvec_tc0_178 0x802FF640 : { KEEP(*(.intvec_tc0_178)) } > pfls0
  .intvec_tc0_179 0x802FF660 : { KEEP(*(.intvec_tc0_179)) } > pfls0
  .intvec_tc0_180 0x802FF680 : { KEEP(*(.intvec_tc0_180)) } > pfls0
  .intvec_tc0_181 0x802FF6A0 : { KEEP(*(.intvec_tc0_181)) } > pfls0
  .intvec_tc0_182 0x802FF6C0 : { KEEP(*(.intvec_tc0_182)) } > pfls0
  .intvec_tc0_183 0x802FF6E0 : { KEEP(*(.intvec_tc0_183)) } > pfls0
  .intvec_tc0_184 0x802FF700 : { KEEP(*(.intvec_tc0_184)) } > pfls0
  .intvec_tc0_185 0x802FF720 : { KEEP(*(.intvec_tc0_185)) } > pfls0
  .intvec_tc0_186 0x802FF740 : { KEEP(*(.intvec_tc0_186)) } > pfls0
  .intvec_tc0_187 0x802FF760 : { KEEP(*(.intvec_tc0_187)) } > pfls0
  .intvec_tc0_188 0x802FF780 : { KEEP(*(.intvec_tc0_188)) } > pfls0
  .intvec_tc0_189 0x802FF7A0 : { KEEP(*(.intvec_tc0_189)) } > pfls0
  .intvec_tc0_190 0x802FF7C0 : { KEEP(*(.intvec_tc0_190)) } > pfls0
  .intvec_tc0_191 0x802FF7E0 : { KEEP(*(.intvec_tc0_191)) } > pfls0
  .intvec_tc0_192 0x802FF800 : { KEEP(*(.intvec_tc0_192)) } > pfls0
  .intvec_tc0_193 0x802FF820 : { KEEP(*(.intvec_tc0_193)) } > pfls0
  .intvec_tc0_194 0x802FF840 : { KEEP(*(.intvec_tc0_194)) } > pfls0
  .intvec_tc0_195 0x802FF860 : { KEEP(*(.intvec_tc0_195)) } > pfls0
  .intvec_tc0_196 0x802FF880 : { KEEP(*(.intvec_tc0_196)) } > pfls0
  .intvec_tc0_197 0x802FF8A0 : { KEEP(*(.intvec_tc0_197)) } > pfls0
  .intvec_tc0_198 0x802FF8C0 : { KEEP(*(.intvec_tc0_198)) } > pfls0
  .intvec_tc0_199 0x802FF8E0 : { KEEP(*(.intvec_tc0_199)) } > pfls0
  .intvec_tc0_200 0x802FF900 : { KEEP(*(.intvec_tc0_200)) } > pfls0
  .intvec_tc0_201 0x802FF920 : { KEEP(*(.intvec_tc0_201)) } > pfls0
  .intvec_tc0_202 0x802FF940 : { KEEP(*(.intvec_tc0_202)) } > pfls0
  .intvec_tc0_203 0x802FF960 : { KEEP(*(.intvec_tc0_203)) } > pfls0
  .intvec_tc0_204 0x802FF980 : { KEEP(*(.intvec_tc0_204)) } > pfls0
  .intvec_tc0_205 0x802FF9A0 : { KEEP(*(.intvec_tc0_205)) } > pfls0
  .intvec_tc0_206 0x802FF9C0 : { KEEP(*(.intvec_tc0_206)) } > pfls0
  .intvec_tc0_207 0x802FF9E0 : { KEEP(*(.intvec_tc0_207)) } > pfls0
  .intvec_tc0_208 0x802FFA00 : { KEEP(*(.intvec_tc0_208)) } > pfls0
  .intvec_tc0_209 0x802FFA20 : { KEEP(*(.intvec_tc0_209)) } > pfls0
  .intvec_tc0_210 0x802FFA40 : { KEEP(*(.intvec_tc0_210)) } > pfls0
  .intvec_tc0_211 0x802FFA60 : { KEEP(*(.intvec_tc0_211)) } > pfls0
  .intvec_tc0_212 0x802FFA80 : { KEEP(*(.intvec_tc0_212)) } > pfls0
  .intvec_tc0_213 0x802FFAA0 : { KEEP(*(.intvec_tc0_213)) } > pfls0
  .intvec_tc0_214 0x802FFAC0 : { KEEP(*(.intvec_tc0_214)) } > pfls0
  .intvec_tc0_215 0x802FFAE0 : { KEEP(*(.intvec_tc0_215)) } > pfls0
  .intvec_tc0_216 0x802FFB00 : { KEEP(*(.intvec_tc0_216)) } > pfls0
  .intvec_tc0_217 0x802FFB20 : { KEEP(*(.intvec_tc0_217)) } > pfls0
  .intvec_tc0_218 0x802FFB40 : { KEEP(*(.intvec_tc0_218)) } > pfls0
  .intvec_tc0_219 0x802FFB60 : { KEEP(*(.intvec_tc0_219)) } > pfls0
  .intvec_tc0_220 0x802FFB80 : { KEEP(*(.intvec_tc0_220)) } > pfls0
  .intvec_tc0_221 0x802FFBA0 : { KEEP(*(.intvec_tc0_221)) } > pfls0
  .intvec_tc0_222 0x802FFBC0 : { KEEP(*(.intvec_tc0_222)) } > pfls0
  .intvec_tc0_223 0x802FFBE0 : { KEEP(*(.intvec_tc0_223)) } > pfls0
  .intvec_tc0_224 0x802FFC00 : { KEEP(*(.intvec_tc0_224)) } > pfls0
  .intvec_tc0_225 0x802FFC20 : { KEEP(*(.intvec_tc0_225)) } > pfls0
  .intvec_tc0_226 0x802FFC40 : { KEEP(*(.intvec_tc0_226)) } > pfls0
  .intvec_tc0_227 0x802FFC60 : { KEEP(*(.intvec_tc0_227)) } > pfls0
  .intvec_tc0_228 0x802FFC80 : { KEEP(*(.intvec_tc0_228)) } > pfls0
  .intvec_tc0_229 0x802FFCA0 : { KEEP(*(.intvec_tc0_229)) } > pfls0
  .intvec_tc0_230 0x802FFCC0 : { KEEP(*(.intvec_tc0_230)) } > pfls0
  .intvec_tc0_231 0x802FFCE0 : { KEEP(*(.intvec_tc0_231)) } > pfls0
  .intvec_tc0_232 0x802FFD00 : { KEEP(*(.intvec_tc0_232)) } > pfls0
  .intvec_tc0_233 0x802FFD20 : { KEEP(*(.intvec_tc0_233)) } > pfls0
  .intvec_tc0_234 0x802FFD40 : { KEEP(*(.intvec_tc0_234)) } > pfls0
  .intvec_tc0_235 0x802FFD60 : { KEEP(*(.intvec_tc0_235)) } > pfls0
  .intvec_tc0_236 0x802FFD80 : { KEEP(*(.intvec_tc0_236)) } > pfls0
  .intvec_tc0_237 0x802FFDA0 : { KEEP(*(.intvec_tc0_237)) } > pfls0
  .intvec_tc0_238 0x802FFDC0 : { KEEP(*(.intvec_tc0_238)) } > pfls0
  .intvec_tc0_239 0x802FFDE0 : { KEEP(*(.intvec_tc0_239)) } > pfls0
  .intvec_tc0_240 0x802FFE00 : { KEEP(*(.intvec_tc0_240)) } > pfls0
  .intvec_tc0_241 0x802FFE20 : { KEEP(*(.intvec_tc0_241)) } > pfls0
  .intvec_tc0_242 0x802FFE40 : { KEEP(*(.intvec_tc0_242)) } > pfls0
  .intvec_tc0_243 0x802FFE60 : { KEEP(*(.intvec_tc0_243)) } > pfls0
  .intvec_tc0_244 0x802FFE80 : { KEEP(*(.intvec_tc0_244)) } > pfls0
  .intvec_tc0_245 0x802FFEA0 : { KEEP(*(.intvec_tc0_245)) } > pfls0
  .intvec_tc0_246 0x802FFEC0 : { KEEP(*(.intvec_tc0_246)) } > pfls0
  .intvec_tc0_247 0x802FFEE0 : { KEEP(*(.intvec_tc0_247)) } > pfls0
  .intvec_tc0_248 0x802FFF00 : { KEEP(*(.intvec_tc0_248)) } > pfls0
  .intvec_tc0_249 0x802FFF20 : { KEEP(*(.intvec_tc0_249)) } > pfls0
  .intvec_tc0_250 0x802FFF40 : { KEEP(*(.intvec_tc0_250)) } > pfls0
  .intvec_tc0_251 0x802FFF60 : { KEEP(*(.intvec_tc0_251)) } > pfls0
  .intvec_tc0_252 0x802FFF80 : { KEEP(*(.intvec_tc0_252)) } > pfls0
  .intvec_tc0_253 0x802FFFA0 : { KEEP(*(.intvec_tc0_253)) } > pfls0
  .intvec_tc0_254 0x802FFFC0 : { KEEP(*(.intvec_tc0_254)) } > pfls0
  .intvec_tc0_255 0x802FFFE0 : { KEEP(*(.intvec_tc0_255)) } > pfls0

  /* Interrupt vector table CPU1: 256 slots x 32 bytes (priority = slot index) */
  .intvec_tc1_0 0x805FC000 : { KEEP(*(.intvec_tc1_0)) } > pfls1
  .intvec_tc1_1 0x805FC020 : { KEEP(*(.intvec_tc1_1)) } > pfls1
  .intvec_tc1_2 0x805FC040 : { KEEP(*(.intvec_tc1_2)) } > pfls1
  .intvec_tc1_3 0x805FC060 : { KEEP(*(.intvec_tc1_3)) } > pfls1
  .intvec_tc1_4 0x805FC080 : { KEEP(*(.intvec_tc1_4)) } > pfls1
  .intvec_tc1_5 0x805FC0A0 : { KEEP(*(.intvec_tc1_5)) } > pfls1
  .intvec_tc1_6 0x805FC0C0 : { KEEP(*(.intvec_tc1_6)) } > pfls1
  .intvec_tc1_7 0x805FC0E0 : { KEEP(*(.intvec_tc1_7)) } > pfls1
  .intvec_tc1_8 0x805FC100 : { KEEP(*(.intvec_tc1_8)) } > pfls1
  .intvec_tc1_9 0x805FC120 : { KEEP(*(.intvec_tc1_9)) } > pfls1
  .intvec_tc1_10 0x805FC140 : { KEEP(*(.intvec_tc1_10)) } > pfls1
  .intvec_tc1_11 0x805FC160 : { KEEP(*(.intvec_tc1_11)) } > pfls1
  .intvec_tc1_12 0x805FC180 : { KEEP(*(.intvec_tc1_12)) } > pfls1
  .intvec_tc1_13 0x805FC1A0 : { KEEP(*(.intvec_tc1_13)) } > pfls1
  .intvec_tc1_14 0x805FC1C0 : { KEEP(*(.intvec_tc1_14)) } > pfls1
  .intvec_tc1_15 0x805FC1E0 : { KEEP(*(.intvec_tc1_15)) } > pfls1
  .intvec_tc1_16 0x805FC200 : { KEEP(*(.intvec_tc1_16)) } > pfls1
  .intvec_tc1_17 0x805FC220 : { KEEP(*(.intvec_tc1_17)) } > pfls1
  .intvec_tc1_18 0x805FC240 : { KEEP(*(.intvec_tc1_18)) } > pfls1
  .intvec_tc1_19 0x805FC260 : { KEEP(*(.intvec_tc1_19)) } > pfls1
  .intvec_tc1_20 0x805FC280 : { KEEP(*(.intvec_tc1_20)) } > pfls1
  .intvec_tc1_21 0x805FC2A0 : { KEEP(*(.intvec_tc1_21)) } > pfls1
  .intvec_tc1_22 0x805FC2C0 : { KEEP(*(.intvec_tc1_22)) } > pfls1
  .intvec_tc1_23 0x805FC2E0 : { KEEP(*(.intvec_tc1_23)) } > pfls1
  .intvec_tc1_24 0x805FC300 : { KEEP(*(.intvec_tc1_24)) } > pfls1
  .intvec_tc1_25 0x805FC320 : { KEEP(*(.intvec_tc1_25)) } > pfls1
  .intvec_tc1_26 0x805FC340 : { KEEP(*(.intvec_tc1_26)) } > pfls1
  .intvec_tc1_27 0x805FC360 : { KEEP(*(.intvec_tc1_27)) } > pfls1
  .intvec_tc1_28 0x805FC380 : { KEEP(*(.intvec_tc1_28)) } > pfls1
  .intvec_tc1_29 0x805FC3A0 : { KEEP(*(.intvec_tc1_29)) } > pfls1
  .intvec_tc1_30 0x805FC3C0 : { KEEP(*(.intvec_tc1_30)) } > pfls1
  .intvec_tc1_31 0x805FC3E0 : { KEEP(*(.intvec_tc1_31)) } > pfls1
  .intvec_tc1_32 0x805FC400 : { KEEP(*(.intvec_tc1_32)) } > pfls1
  .intvec_tc1_33 0x805FC420 : { KEEP(*(.intvec_tc1_33)) } > pfls1
  .intvec_tc1_34 0x805FC440 : { KEEP(*(.intvec_tc1_34)) } > pfls1
  .intvec_tc1_35 0x805FC460 : { KEEP(*(.intvec_tc1_35)) } > pfls1
  .intvec_tc1_36 0x805FC480 : { KEEP(*(.intvec_tc1_36)) } > pfls1
  .intvec_tc1_37 0x805FC4A0 : { KEEP(*(.intvec_tc1_37)) } > pfls1
  .intvec_tc1_38 0x805FC4C0 : { KEEP(*(.intvec_tc1_38)) } > pfls1
  .intvec_tc1_39 0x805FC4E0 : { KEEP(*(.intvec_tc1_39)) } > pfls1
  .intvec_tc1_40 0x805FC500 : { KEEP(*(.intvec_tc1_40)) } > pfls1
  .intvec_tc1_41 0x805FC520 : { KEEP(*(.intvec_tc1_41)) } > pfls1
  .intvec_tc1_42 0x805FC540 : { KEEP(*(.intvec_tc1_42)) } > pfls1
  .intvec_tc1_43 0x805FC560 : { KEEP(*(.intvec_tc1_43)) } > pfls1
  .intvec_tc1_44 0x805FC580 : { KEEP(*(.intvec_tc1_44)) } > pfls1
  .intvec_tc1_45 0x805FC5A0 : { KEEP(*(.intvec_tc1_45)) } > pfls1
  .intvec_tc1_46 0x805FC5C0 : { KEEP(*(.intvec_tc1_46)) } > pfls1
  .intvec_tc1_47 0x805FC5E0 : { KEEP(*(.intvec_tc1_47)) } > pfls1
  .intvec_tc1_48 0x805FC600 : { KEEP(*(.intvec_tc1_48)) } > pfls1
  .intvec_tc1_49 0x805FC620 : { KEEP(*(.intvec_tc1_49)) } > pfls1
  .intvec_tc1_50 0x805FC640 : { KEEP(*(.intvec_tc1_50)) } > pfls1
  .intvec_tc1_51 0x805FC660 : { KEEP(*(.intvec_tc1_51)) } > pfls1
  .intvec_tc1_52 0x805FC680 : { KEEP(*(.intvec_tc1_52)) } > pfls1
  .intvec_tc1_53 0x805FC6A0 : { KEEP(*(.intvec_tc1_53)) } > pfls1
  .intvec_tc1_54 0x805FC6C0 : { KEEP(*(.intvec_tc1_54)) } > pfls1
  .intvec_tc1_55 0x805FC6E0 : { KEEP(*(.intvec_tc1_55)) } > pfls1
  .intvec_tc1_56 0x805FC700 : { KEEP(*(.intvec_tc1_56)) } > pfls1
  .intvec_tc1_57 0x805FC720 : { KEEP(*(.intvec_tc1_57)) } > pfls1
  .intvec_tc1_58 0x805FC740 : { KEEP(*(.intvec_tc1_58)) } > pfls1
  .intvec_tc1_59 0x805FC760 : { KEEP(*(.intvec_tc1_59)) } > pfls1
  .intvec_tc1_60 0x805FC780 : { KEEP(*(.intvec_tc1_60)) } > pfls1
  .intvec_tc1_61 0x805FC7A0 : { KEEP(*(.intvec_tc1_61)) } > pfls1
  .intvec_tc1_62 0x805FC7C0 : { KEEP(*(.intvec_tc1_62)) } > pfls1
  .intvec_tc1_63 0x805FC7E0 : { KEEP(*(.intvec_tc1_63)) } > pfls1
  .intvec_tc1_64 0x805FC800 : { KEEP(*(.intvec_tc1_64)) } > pfls1
  .intvec_tc1_65 0x805FC820 : { KEEP(*(.intvec_tc1_65)) } > pfls1
  .intvec_tc1_66 0x805FC840 : { KEEP(*(.intvec_tc1_66)) } > pfls1
  .intvec_tc1_67 0x805FC860 : { KEEP(*(.intvec_tc1_67)) } > pfls1
  .intvec_tc1_68 0x805FC880 : { KEEP(*(.intvec_tc1_68)) } > pfls1
  .intvec_tc1_69 0x805FC8A0 : { KEEP(*(.intvec_tc1_69)) } > pfls1
  .intvec_tc1_70 0x805FC8C0 : { KEEP(*(.intvec_tc1_70)) } > pfls1
  .intvec_tc1_71 0x805FC8E0 : { KEEP(*(.intvec_tc1_71)) } > pfls1
  .intvec_tc1_72 0x805FC900 : { KEEP(*(.intvec_tc1_72)) } > pfls1
  .intvec_tc1_73 0x805FC920 : { KEEP(*(.intvec_tc1_73)) } > pfls1
  .intvec_tc1_74 0x805FC940 : { KEEP(*(.intvec_tc1_74)) } > pfls1
  .intvec_tc1_75 0x805FC960 : { KEEP(*(.intvec_tc1_75)) } > pfls1
  .intvec_tc1_76 0x805FC980 : { KEEP(*(.intvec_tc1_76)) } > pfls1
  .intvec_tc1_77 0x805FC9A0 : { KEEP(*(.intvec_tc1_77)) } > pfls1
  .intvec_tc1_78 0x805FC9C0 : { KEEP(*(.intvec_tc1_78)) } > pfls1
  .intvec_tc1_79 0x805FC9E0 : { KEEP(*(.intvec_tc1_79)) } > pfls1
  .intvec_tc1_80 0x805FCA00 : { KEEP(*(.intvec_tc1_80)) } > pfls1
  .intvec_tc1_81 0x805FCA20 : { KEEP(*(.intvec_tc1_81)) } > pfls1
  .intvec_tc1_82 0x805FCA40 : { KEEP(*(.intvec_tc1_82)) } > pfls1
  .intvec_tc1_83 0x805FCA60 : { KEEP(*(.intvec_tc1_83)) } > pfls1
  .intvec_tc1_84 0x805FCA80 : { KEEP(*(.intvec_tc1_84)) } > pfls1
  .intvec_tc1_85 0x805FCAA0 : { KEEP(*(.intvec_tc1_85)) } > pfls1
  .intvec_tc1_86 0x805FCAC0 : { KEEP(*(.intvec_tc1_86)) } > pfls1
  .intvec_tc1_87 0x805FCAE0 : { KEEP(*(.intvec_tc1_87)) } > pfls1
  .intvec_tc1_88 0x805FCB00 : { KEEP(*(.intvec_tc1_88)) } > pfls1
  .intvec_tc1_89 0x805FCB20 : { KEEP(*(.intvec_tc1_89)) } > pfls1
  .intvec_tc1_90 0x805FCB40 : { KEEP(*(.intvec_tc1_90)) } > pfls1
  .intvec_tc1_91 0x805FCB60 : { KEEP(*(.intvec_tc1_91)) } > pfls1
  .intvec_tc1_92 0x805FCB80 : { KEEP(*(.intvec_tc1_92)) } > pfls1
  .intvec_tc1_93 0x805FCBA0 : { KEEP(*(.intvec_tc1_93)) } > pfls1
  .intvec_tc1_94 0x805FCBC0 : { KEEP(*(.intvec_tc1_94)) } > pfls1
  .intvec_tc1_95 0x805FCBE0 : { KEEP(*(.intvec_tc1_95)) } > pfls1
  .intvec_tc1_96 0x805FCC00 : { KEEP(*(.intvec_tc1_96)) } > pfls1
  .intvec_tc1_97 0x805FCC20 : { KEEP(*(.intvec_tc1_97)) } > pfls1
  .intvec_tc1_98 0x805FCC40 : { KEEP(*(.intvec_tc1_98)) } > pfls1
  .intvec_tc1_99 0x805FCC60 : { KEEP(*(.intvec_tc1_99)) } > pfls1
  .intvec_tc1_100 0x805FCC80 : { KEEP(*(.intvec_tc1_100)) } > pfls1
  .intvec_tc1_101 0x805FCCA0 : { KEEP(*(.intvec_tc1_101)) } > pfls1
  .intvec_tc1_102 0x805FCCC0 : { KEEP(*(.intvec_tc1_102)) } > pfls1
  .intvec_tc1_103 0x805FCCE0 : { KEEP(*(.intvec_tc1_103)) } > pfls1
  .intvec_tc1_104 0x805FCD00 : { KEEP(*(.intvec_tc1_104)) } > pfls1
  .intvec_tc1_105 0x805FCD20 : { KEEP(*(.intvec_tc1_105)) } > pfls1
  .intvec_tc1_106 0x805FCD40 : { KEEP(*(.intvec_tc1_106)) } > pfls1
  .intvec_tc1_107 0x805FCD60 : { KEEP(*(.intvec_tc1_107)) } > pfls1
  .intvec_tc1_108 0x805FCD80 : { KEEP(*(.intvec_tc1_108)) } > pfls1
  .intvec_tc1_109 0x805FCDA0 : { KEEP(*(.intvec_tc1_109)) } > pfls1
  .intvec_tc1_110 0x805FCDC0 : { KEEP(*(.intvec_tc1_110)) } > pfls1
  .intvec_tc1_111 0x805FCDE0 : { KEEP(*(.intvec_tc1_111)) } > pfls1
  .intvec_tc1_112 0x805FCE00 : { KEEP(*(.intvec_tc1_112)) } > pfls1
  .intvec_tc1_113 0x805FCE20 : { KEEP(*(.intvec_tc1_113)) } > pfls1
  .intvec_tc1_114 0x805FCE40 : { KEEP(*(.intvec_tc1_114)) } > pfls1
  .intvec_tc1_115 0x805FCE60 : { KEEP(*(.intvec_tc1_115)) } > pfls1
  .intvec_tc1_116 0x805FCE80 : { KEEP(*(.intvec_tc1_116)) } > pfls1
  .intvec_tc1_117 0x805FCEA0 : { KEEP(*(.intvec_tc1_117)) } > pfls1
  .intvec_tc1_118 0x805FCEC0 : { KEEP(*(.intvec_tc1_118)) } > pfls1
  .intvec_tc1_119 0x805FCEE0 : { KEEP(*(.intvec_tc1_119)) } > pfls1
  .intvec_tc1_120 0x805FCF00 : { KEEP(*(.intvec_tc1_120)) } > pfls1
  .intvec_tc1_121 0x805FCF20 : { KEEP(*(.intvec_tc1_121)) } > pfls1
  .intvec_tc1_122 0x805FCF40 : { KEEP(*(.intvec_tc1_122)) } > pfls1
  .intvec_tc1_123 0x805FCF60 : { KEEP(*(.intvec_tc1_123)) } > pfls1
  .intvec_tc1_124 0x805FCF80 : { KEEP(*(.intvec_tc1_124)) } > pfls1
  .intvec_tc1_125 0x805FCFA0 : { KEEP(*(.intvec_tc1_125)) } > pfls1
  .intvec_tc1_126 0x805FCFC0 : { KEEP(*(.intvec_tc1_126)) } > pfls1
  .intvec_tc1_127 0x805FCFE0 : { KEEP(*(.intvec_tc1_127)) } > pfls1
  .intvec_tc1_128 0x805FD000 : { KEEP(*(.intvec_tc1_128)) } > pfls1
  .intvec_tc1_129 0x805FD020 : { KEEP(*(.intvec_tc1_129)) } > pfls1
  .intvec_tc1_130 0x805FD040 : { KEEP(*(.intvec_tc1_130)) } > pfls1
  .intvec_tc1_131 0x805FD060 : { KEEP(*(.intvec_tc1_131)) } > pfls1
  .intvec_tc1_132 0x805FD080 : { KEEP(*(.intvec_tc1_132)) } > pfls1
  .intvec_tc1_133 0x805FD0A0 : { KEEP(*(.intvec_tc1_133)) } > pfls1
  .intvec_tc1_134 0x805FD0C0 : { KEEP(*(.intvec_tc1_134)) } > pfls1
  .intvec_tc1_135 0x805FD0E0 : { KEEP(*(.intvec_tc1_135)) } > pfls1
  .intvec_tc1_136 0x805FD100 : { KEEP(*(.intvec_tc1_136)) } > pfls1
  .intvec_tc1_137 0x805FD120 : { KEEP(*(.intvec_tc1_137)) } > pfls1
  .intvec_tc1_138 0x805FD140 : { KEEP(*(.intvec_tc1_138)) } > pfls1
  .intvec_tc1_139 0x805FD160 : { KEEP(*(.intvec_tc1_139)) } > pfls1
  .intvec_tc1_140 0x805FD180 : { KEEP(*(.intvec_tc1_140)) } > pfls1
  .intvec_tc1_141 0x805FD1A0 : { KEEP(*(.intvec_tc1_141)) } > pfls1
  .intvec_tc1_142 0x805FD1C0 : { KEEP(*(.intvec_tc1_142)) } > pfls1
  .intvec_tc1_143 0x805FD1E0 : { KEEP(*(.intvec_tc1_143)) } > pfls1
  .intvec_tc1_144 0x805FD200 : { KEEP(*(.intvec_tc1_144)) } > pfls1
  .intvec_tc1_145 0x805FD220 : { KEEP(*(.intvec_tc1_145)) } > pfls1
  .intvec_tc1_146 0x805FD240 : { KEEP(*(.intvec_tc1_146)) } > pfls1
  .intvec_tc1_147 0x805FD260 : { KEEP(*(.intvec_tc1_147)) } > pfls1
  .intvec_tc1_148 0x805FD280 : { KEEP(*(.intvec_tc1_148)) } > pfls1
  .intvec_tc1_149 0x805FD2A0 : { KEEP(*(.intvec_tc1_149)) } > pfls1
  .intvec_tc1_150 0x805FD2C0 : { KEEP(*(.intvec_tc1_150)) } > pfls1
  .intvec_tc1_151 0x805FD2E0 : { KEEP(*(.intvec_tc1_151)) } > pfls1
  .intvec_tc1_152 0x805FD300 : { KEEP(*(.intvec_tc1_152)) } > pfls1
  .intvec_tc1_153 0x805FD320 : { KEEP(*(.intvec_tc1_153)) } > pfls1
  .intvec_tc1_154 0x805FD340 : { KEEP(*(.intvec_tc1_154)) } > pfls1
  .intvec_tc1_155 0x805FD360 : { KEEP(*(.intvec_tc1_155)) } > pfls1
  .intvec_tc1_156 0x805FD380 : { KEEP(*(.intvec_tc1_156)) } > pfls1
  .intvec_tc1_157 0x805FD3A0 : { KEEP(*(.intvec_tc1_157)) } > pfls1
  .intvec_tc1_158 0x805FD3C0 : { KEEP(*(.intvec_tc1_158)) } > pfls1
  .intvec_tc1_159 0x805FD3E0 : { KEEP(*(.intvec_tc1_159)) } > pfls1
  .intvec_tc1_160 0x805FD400 : { KEEP(*(.intvec_tc1_160)) } > pfls1
  .intvec_tc1_161 0x805FD420 : { KEEP(*(.intvec_tc1_161)) } > pfls1
  .intvec_tc1_162 0x805FD440 : { KEEP(*(.intvec_tc1_162)) } > pfls1
  .intvec_tc1_163 0x805FD460 : { KEEP(*(.intvec_tc1_163)) } > pfls1
  .intvec_tc1_164 0x805FD480 : { KEEP(*(.intvec_tc1_164)) } > pfls1
  .intvec_tc1_165 0x805FD4A0 : { KEEP(*(.intvec_tc1_165)) } > pfls1
  .intvec_tc1_166 0x805FD4C0 : { KEEP(*(.intvec_tc1_166)) } > pfls1
  .intvec_tc1_167 0x805FD4E0 : { KEEP(*(.intvec_tc1_167)) } > pfls1
  .intvec_tc1_168 0x805FD500 : { KEEP(*(.intvec_tc1_168)) } > pfls1
  .intvec_tc1_169 0x805FD520 : { KEEP(*(.intvec_tc1_169)) } > pfls1
  .intvec_tc1_170 0x805FD540 : { KEEP(*(.intvec_tc1_170)) } > pfls1
  .intvec_tc1_171 0x805FD560 : { KEEP(*(.intvec_tc1_171)) } > pfls1
  .intvec_tc1_172 0x805FD580 : { KEEP(*(.intvec_tc1_172)) } > pfls1
  .intvec_tc1_173 0x805FD5A0 : { KEEP(*(.intvec_tc1_173)) } > pfls1
  .intvec_tc1_174 0x805FD5C0 : { KEEP(*(.intvec_tc1_174)) } > pfls1
  .intvec_tc1_175 0x805FD5E0 : { KEEP(*(.intvec_tc1_175)) } > pfls1
  .intvec_tc1_176 0x805FD600 : { KEEP(*(.intvec_tc1_176)) } > pfls1
  .intvec_tc1_177 0x805FD620 : { KEEP(*(.intvec_tc1_177)) } > pfls1
  .intvec_tc1_178 0x805FD640 : { KEEP(*(.intvec_tc1_178)) } > pfls1
  .intvec_tc1_179 0x805FD660 : { KEEP(*(.intvec_tc1_179)) } > pfls1
  .intvec_tc1_180 0x805FD680 : { KEEP(*(.intvec_tc1_180)) } > pfls1
  .intvec_tc1_181 0x805FD6A0 : { KEEP(*(.intvec_tc1_181)) } > pfls1
  .intvec_tc1_182 0x805FD6C0 : { KEEP(*(.intvec_tc1_182)) } > pfls1
  .intvec_tc1_183 0x805FD6E0 : { KEEP(*(.intvec_tc1_183)) } > pfls1
  .intvec_tc1_184 0x805FD700 : { KEEP(*(.intvec_tc1_184)) } > pfls1
  .intvec_tc1_185 0x805FD720 : { KEEP(*(.intvec_tc1_185)) } > pfls1
  .intvec_tc1_186 0x805FD740 : { KEEP(*(.intvec_tc1_186)) } > pfls1
  .intvec_tc1_187 0x805FD760 : { KEEP(*(.intvec_tc1_187)) } > pfls1
  .intvec_tc1_188 0x805FD780 : { KEEP(*(.intvec_tc1_188)) } > pfls1
  .intvec_tc1_189 0x805FD7A0 : { KEEP(*(.intvec_tc1_189)) } > pfls1
  .intvec_tc1_190 0x805FD7C0 : { KEEP(*(.intvec_tc1_190)) } > pfls1
  .intvec_tc1_191 0x805FD7E0 : { KEEP(*(.intvec_tc1_191)) } > pfls1
  .intvec_tc1_192 0x805FD800 : { KEEP(*(.intvec_tc1_192)) } > pfls1
  .intvec_tc1_193 0x805FD820 : { KEEP(*(.intvec_tc1_193)) } > pfls1
  .intvec_tc1_194 0x805FD840 : { KEEP(*(.intvec_tc1_194)) } > pfls1
  .intvec_tc1_195 0x805FD860 : { KEEP(*(.intvec_tc1_195)) } > pfls1
  .intvec_tc1_196 0x805FD880 : { KEEP(*(.intvec_tc1_196)) } > pfls1
  .intvec_tc1_197 0x805FD8A0 : { KEEP(*(.intvec_tc1_197)) } > pfls1
  .intvec_tc1_198 0x805FD8C0 : { KEEP(*(.intvec_tc1_198)) } > pfls1
  .intvec_tc1_199 0x805FD8E0 : { KEEP(*(.intvec_tc1_199)) } > pfls1
  .intvec_tc1_200 0x805FD900 : { KEEP(*(.intvec_tc1_200)) } > pfls1
  .intvec_tc1_201 0x805FD920 : { KEEP(*(.intvec_tc1_201)) } > pfls1
  .intvec_tc1_202 0x805FD940 : { KEEP(*(.intvec_tc1_202)) } > pfls1
  .intvec_tc1_203 0x805FD960 : { KEEP(*(.intvec_tc1_203)) } > pfls1
  .intvec_tc1_204 0x805FD980 : { KEEP(*(.intvec_tc1_204)) } > pfls1
  .intvec_tc1_205 0x805FD9A0 : { KEEP(*(.intvec_tc1_205)) } > pfls1
  .intvec_tc1_206 0x805FD9C0 : { KEEP(*(.intvec_tc1_206)) } > pfls1
  .intvec_tc1_207 0x805FD9E0 : { KEEP(*(.intvec_tc1_207)) } > pfls1
  .intvec_tc1_208 0x805FDA00 : { KEEP(*(.intvec_tc1_208)) } > pfls1
  .intvec_tc1_209 0x805FDA20 : { KEEP(*(.intvec_tc1_209)) } > pfls1
  .intvec_tc1_210 0x805FDA40 : { KEEP(*(.intvec_tc1_210)) } > pfls1
  .intvec_tc1_211 0x805FDA60 : { KEEP(*(.intvec_tc1_211)) } > pfls1
  .intvec_tc1_212 0x805FDA80 : { KEEP(*(.intvec_tc1_212)) } > pfls1
  .intvec_tc1_213 0x805FDAA0 : { KEEP(*(.intvec_tc1_213)) } > pfls1
  .intvec_tc1_214 0x805FDAC0 : { KEEP(*(.intvec_tc1_214)) } > pfls1
  .intvec_tc1_215 0x805FDAE0 : { KEEP(*(.intvec_tc1_215)) } > pfls1
  .intvec_tc1_216 0x805FDB00 : { KEEP(*(.intvec_tc1_216)) } > pfls1
  .intvec_tc1_217 0x805FDB20 : { KEEP(*(.intvec_tc1_217)) } > pfls1
  .intvec_tc1_218 0x805FDB40 : { KEEP(*(.intvec_tc1_218)) } > pfls1
  .intvec_tc1_219 0x805FDB60 : { KEEP(*(.intvec_tc1_219)) } > pfls1
  .intvec_tc1_220 0x805FDB80 : { KEEP(*(.intvec_tc1_220)) } > pfls1
  .intvec_tc1_221 0x805FDBA0 : { KEEP(*(.intvec_tc1_221)) } > pfls1
  .intvec_tc1_222 0x805FDBC0 : { KEEP(*(.intvec_tc1_222)) } > pfls1
  .intvec_tc1_223 0x805FDBE0 : { KEEP(*(.intvec_tc1_223)) } > pfls1
  .intvec_tc1_224 0x805FDC00 : { KEEP(*(.intvec_tc1_224)) } > pfls1
  .intvec_tc1_225 0x805FDC20 : { KEEP(*(.intvec_tc1_225)) } > pfls1
  .intvec_tc1_226 0x805FDC40 : { KEEP(*(.intvec_tc1_226)) } > pfls1
  .intvec_tc1_227 0x805FDC60 : { KEEP(*(.intvec_tc1_227)) } > pfls1
  .intvec_tc1_228 0x805FDC80 : { KEEP(*(.intvec_tc1_228)) } > pfls1
  .intvec_tc1_229 0x805FDCA0 : { KEEP(*(.intvec_tc1_229)) } > pfls1
  .intvec_tc1_230 0x805FDCC0 : { KEEP(*(.intvec_tc1_230)) } > pfls1
  .intvec_tc1_231 0x805FDCE0 : { KEEP(*(.intvec_tc1_231)) } > pfls1
  .intvec_tc1_232 0x805FDD00 : { KEEP(*(.intvec_tc1_232)) } > pfls1
  .intvec_tc1_233 0x805FDD20 : { KEEP(*(.intvec_tc1_233)) } > pfls1
  .intvec_tc1_234 0x805FDD40 : { KEEP(*(.intvec_tc1_234)) } > pfls1
  .intvec_tc1_235 0x805FDD60 : { KEEP(*(.intvec_tc1_235)) } > pfls1
  .intvec_tc1_236 0x805FDD80 : { KEEP(*(.intvec_tc1_236)) } > pfls1
  .intvec_tc1_237 0x805FDDA0 : { KEEP(*(.intvec_tc1_237)) } > pfls1
  .intvec_tc1_238 0x805FDDC0 : { KEEP(*(.intvec_tc1_238)) } > pfls1
  .intvec_tc1_239 0x805FDDE0 : { KEEP(*(.intvec_tc1_239)) } > pfls1
  .intvec_tc1_240 0x805FDE00 : { KEEP(*(.intvec_tc1_240)) } > pfls1
  .intvec_tc1_241 0x805FDE20 : { KEEP(*(.intvec_tc1_241)) } > pfls1
  .intvec_tc1_242 0x805FDE40 : { KEEP(*(.intvec_tc1_242)) } > pfls1
  .intvec_tc1_243 0x805FDE60 : { KEEP(*(.intvec_tc1_243)) } > pfls1
  .intvec_tc1_244 0x805FDE80 : { KEEP(*(.intvec_tc1_244)) } > pfls1
  .intvec_tc1_245 0x805FDEA0 : { KEEP(*(.intvec_tc1_245)) } > pfls1
  .intvec_tc1_246 0x805FDEC0 : { KEEP(*(.intvec_tc1_246)) } > pfls1
  .intvec_tc1_247 0x805FDEE0 : { KEEP(*(.intvec_tc1_247)) } > pfls1
  .intvec_tc1_248 0x805FDF00 : { KEEP(*(.intvec_tc1_248)) } > pfls1
  .intvec_tc1_249 0x805FDF20 : { KEEP(*(.intvec_tc1_249)) } > pfls1
  .intvec_tc1_250 0x805FDF40 : { KEEP(*(.intvec_tc1_250)) } > pfls1
  .intvec_tc1_251 0x805FDF60 : { KEEP(*(.intvec_tc1_251)) } > pfls1
  .intvec_tc1_252 0x805FDF80 : { KEEP(*(.intvec_tc1_252)) } > pfls1
  .intvec_tc1_253 0x805FDFA0 : { KEEP(*(.intvec_tc1_253)) } > pfls1
  .intvec_tc1_254 0x805FDFC0 : { KEEP(*(.intvec_tc1_254)) } > pfls1
  .intvec_tc1_255 0x805FDFE0 : { KEEP(*(.intvec_tc1_255)) } > pfls1

  /* Interrupt vector table CPU2: 256 slots x 32 bytes (priority = slot index) */
  .intvec_tc2_0 0x805FE000 : { KEEP(*(.intvec_tc2_0)) } > pfls1
  .intvec_tc2_1 0x805FE020 : { KEEP(*(.intvec_tc2_1)) } > pfls1
  .intvec_tc2_2 0x805FE040 : { KEEP(*(.intvec_tc2_2)) } > pfls1
  .intvec_tc2_3 0x805FE060 : { KEEP(*(.intvec_tc2_3)) } > pfls1
  .intvec_tc2_4 0x805FE080 : { KEEP(*(.intvec_tc2_4)) } > pfls1
  .intvec_tc2_5 0x805FE0A0 : { KEEP(*(.intvec_tc2_5)) } > pfls1
  .intvec_tc2_6 0x805FE0C0 : { KEEP(*(.intvec_tc2_6)) } > pfls1
  .intvec_tc2_7 0x805FE0E0 : { KEEP(*(.intvec_tc2_7)) } > pfls1
  .intvec_tc2_8 0x805FE100 : { KEEP(*(.intvec_tc2_8)) } > pfls1
  .intvec_tc2_9 0x805FE120 : { KEEP(*(.intvec_tc2_9)) } > pfls1
  .intvec_tc2_10 0x805FE140 : { KEEP(*(.intvec_tc2_10)) } > pfls1
  .intvec_tc2_11 0x805FE160 : { KEEP(*(.intvec_tc2_11)) } > pfls1
  .intvec_tc2_12 0x805FE180 : { KEEP(*(.intvec_tc2_12)) } > pfls1
  .intvec_tc2_13 0x805FE1A0 : { KEEP(*(.intvec_tc2_13)) } > pfls1
  .intvec_tc2_14 0x805FE1C0 : { KEEP(*(.intvec_tc2_14)) } > pfls1
  .intvec_tc2_15 0x805FE1E0 : { KEEP(*(.intvec_tc2_15)) } > pfls1
  .intvec_tc2_16 0x805FE200 : { KEEP(*(.intvec_tc2_16)) } > pfls1
  .intvec_tc2_17 0x805FE220 : { KEEP(*(.intvec_tc2_17)) } > pfls1
  .intvec_tc2_18 0x805FE240 : { KEEP(*(.intvec_tc2_18)) } > pfls1
  .intvec_tc2_19 0x805FE260 : { KEEP(*(.intvec_tc2_19)) } > pfls1
  .intvec_tc2_20 0x805FE280 : { KEEP(*(.intvec_tc2_20)) } > pfls1
  .intvec_tc2_21 0x805FE2A0 : { KEEP(*(.intvec_tc2_21)) } > pfls1
  .intvec_tc2_22 0x805FE2C0 : { KEEP(*(.intvec_tc2_22)) } > pfls1
  .intvec_tc2_23 0x805FE2E0 : { KEEP(*(.intvec_tc2_23)) } > pfls1
  .intvec_tc2_24 0x805FE300 : { KEEP(*(.intvec_tc2_24)) } > pfls1
  .intvec_tc2_25 0x805FE320 : { KEEP(*(.intvec_tc2_25)) } > pfls1
  .intvec_tc2_26 0x805FE340 : { KEEP(*(.intvec_tc2_26)) } > pfls1
  .intvec_tc2_27 0x805FE360 : { KEEP(*(.intvec_tc2_27)) } > pfls1
  .intvec_tc2_28 0x805FE380 : { KEEP(*(.intvec_tc2_28)) } > pfls1
  .intvec_tc2_29 0x805FE3A0 : { KEEP(*(.intvec_tc2_29)) } > pfls1
  .intvec_tc2_30 0x805FE3C0 : { KEEP(*(.intvec_tc2_30)) } > pfls1
  .intvec_tc2_31 0x805FE3E0 : { KEEP(*(.intvec_tc2_31)) } > pfls1
  .intvec_tc2_32 0x805FE400 : { KEEP(*(.intvec_tc2_32)) } > pfls1
  .intvec_tc2_33 0x805FE420 : { KEEP(*(.intvec_tc2_33)) } > pfls1
  .intvec_tc2_34 0x805FE440 : { KEEP(*(.intvec_tc2_34)) } > pfls1
  .intvec_tc2_35 0x805FE460 : { KEEP(*(.intvec_tc2_35)) } > pfls1
  .intvec_tc2_36 0x805FE480 : { KEEP(*(.intvec_tc2_36)) } > pfls1
  .intvec_tc2_37 0x805FE4A0 : { KEEP(*(.intvec_tc2_37)) } > pfls1
  .intvec_tc2_38 0x805FE4C0 : { KEEP(*(.intvec_tc2_38)) } > pfls1
  .intvec_tc2_39 0x805FE4E0 : { KEEP(*(.intvec_tc2_39)) } > pfls1
  .intvec_tc2_40 0x805FE500 : { KEEP(*(.intvec_tc2_40)) } > pfls1
  .intvec_tc2_41 0x805FE520 : { KEEP(*(.intvec_tc2_41)) } > pfls1
  .intvec_tc2_42 0x805FE540 : { KEEP(*(.intvec_tc2_42)) } > pfls1
  .intvec_tc2_43 0x805FE560 : { KEEP(*(.intvec_tc2_43)) } > pfls1
  .intvec_tc2_44 0x805FE580 : { KEEP(*(.intvec_tc2_44)) } > pfls1
  .intvec_tc2_45 0x805FE5A0 : { KEEP(*(.intvec_tc2_45)) } > pfls1
  .intvec_tc2_46 0x805FE5C0 : { KEEP(*(.intvec_tc2_46)) } > pfls1
  .intvec_tc2_47 0x805FE5E0 : { KEEP(*(.intvec_tc2_47)) } > pfls1
  .intvec_tc2_48 0x805FE600 : { KEEP(*(.intvec_tc2_48)) } > pfls1
  .intvec_tc2_49 0x805FE620 : { KEEP(*(.intvec_tc2_49)) } > pfls1
  .intvec_tc2_50 0x805FE640 : { KEEP(*(.intvec_tc2_50)) } > pfls1
  .intvec_tc2_51 0x805FE660 : { KEEP(*(.intvec_tc2_51)) } > pfls1
  .intvec_tc2_52 0x805FE680 : { KEEP(*(.intvec_tc2_52)) } > pfls1
  .intvec_tc2_53 0x805FE6A0 : { KEEP(*(.intvec_tc2_53)) } > pfls1
  .intvec_tc2_54 0x805FE6C0 : { KEEP(*(.intvec_tc2_54)) } > pfls1
  .intvec_tc2_55 0x805FE6E0 : { KEEP(*(.intvec_tc2_55)) } > pfls1
  .intvec_tc2_56 0x805FE700 : { KEEP(*(.intvec_tc2_56)) } > pfls1
  .intvec_tc2_57 0x805FE720 : { KEEP(*(.intvec_tc2_57)) } > pfls1
  .intvec_tc2_58 0x805FE740 : { KEEP(*(.intvec_tc2_58)) } > pfls1
  .intvec_tc2_59 0x805FE760 : { KEEP(*(.intvec_tc2_59)) } > pfls1
  .intvec_tc2_60 0x805FE780 : { KEEP(*(.intvec_tc2_60)) } > pfls1
  .intvec_tc2_61 0x805FE7A0 : { KEEP(*(.intvec_tc2_61)) } > pfls1
  .intvec_tc2_62 0x805FE7C0 : { KEEP(*(.intvec_tc2_62)) } > pfls1
  .intvec_tc2_63 0x805FE7E0 : { KEEP(*(.intvec_tc2_63)) } > pfls1
  .intvec_tc2_64 0x805FE800 : { KEEP(*(.intvec_tc2_64)) } > pfls1
  .intvec_tc2_65 0x805FE820 : { KEEP(*(.intvec_tc2_65)) } > pfls1
  .intvec_tc2_66 0x805FE840 : { KEEP(*(.intvec_tc2_66)) } > pfls1
  .intvec_tc2_67 0x805FE860 : { KEEP(*(.intvec_tc2_67)) } > pfls1
  .intvec_tc2_68 0x805FE880 : { KEEP(*(.intvec_tc2_68)) } > pfls1
  .intvec_tc2_69 0x805FE8A0 : { KEEP(*(.intvec_tc2_69)) } > pfls1
  .intvec_tc2_70 0x805FE8C0 : { KEEP(*(.intvec_tc2_70)) } > pfls1
  .intvec_tc2_71 0x805FE8E0 : { KEEP(*(.intvec_tc2_71)) } > pfls1
  .intvec_tc2_72 0x805FE900 : { KEEP(*(.intvec_tc2_72)) } > pfls1
  .intvec_tc2_73 0x805FE920 : { KEEP(*(.intvec_tc2_73)) } > pfls1
  .intvec_tc2_74 0x805FE940 : { KEEP(*(.intvec_tc2_74)) } > pfls1
  .intvec_tc2_75 0x805FE960 : { KEEP(*(.intvec_tc2_75)) } > pfls1
  .intvec_tc2_76 0x805FE980 : { KEEP(*(.intvec_tc2_76)) } > pfls1
  .intvec_tc2_77 0x805FE9A0 : { KEEP(*(.intvec_tc2_77)) } > pfls1
  .intvec_tc2_78 0x805FE9C0 : { KEEP(*(.intvec_tc2_78)) } > pfls1
  .intvec_tc2_79 0x805FE9E0 : { KEEP(*(.intvec_tc2_79)) } > pfls1
  .intvec_tc2_80 0x805FEA00 : { KEEP(*(.intvec_tc2_80)) } > pfls1
  .intvec_tc2_81 0x805FEA20 : { KEEP(*(.intvec_tc2_81)) } > pfls1
  .intvec_tc2_82 0x805FEA40 : { KEEP(*(.intvec_tc2_82)) } > pfls1
  .intvec_tc2_83 0x805FEA60 : { KEEP(*(.intvec_tc2_83)) } > pfls1
  .intvec_tc2_84 0x805FEA80 : { KEEP(*(.intvec_tc2_84)) } > pfls1
  .intvec_tc2_85 0x805FEAA0 : { KEEP(*(.intvec_tc2_85)) } > pfls1
  .intvec_tc2_86 0x805FEAC0 : { KEEP(*(.intvec_tc2_86)) } > pfls1
  .intvec_tc2_87 0x805FEAE0 : { KEEP(*(.intvec_tc2_87)) } > pfls1
  .intvec_tc2_88 0x805FEB00 : { KEEP(*(.intvec_tc2_88)) } > pfls1
  .intvec_tc2_89 0x805FEB20 : { KEEP(*(.intvec_tc2_89)) } > pfls1
  .intvec_tc2_90 0x805FEB40 : { KEEP(*(.intvec_tc2_90)) } > pfls1
  .intvec_tc2_91 0x805FEB60 : { KEEP(*(.intvec_tc2_91)) } > pfls1
  .intvec_tc2_92 0x805FEB80 : { KEEP(*(.intvec_tc2_92)) } > pfls1
  .intvec_tc2_93 0x805FEBA0 : { KEEP(*(.intvec_tc2_93)) } > pfls1
  .intvec_tc2_94 0x805FEBC0 : { KEEP(*(.intvec_tc2_94)) } > pfls1
  .intvec_tc2_95 0x805FEBE0 : { KEEP(*(.intvec_tc2_95)) } > pfls1
  .intvec_tc2_96 0x805FEC00 : { KEEP(*(.intvec_tc2_96)) } > pfls1
  .intvec_tc2_97 0x805FEC20 : { KEEP(*(.intvec_tc2_97)) } > pfls1
  .intvec_tc2_98 0x805FEC40 : { KEEP(*(.intvec_tc2_98)) } > pfls1
  .intvec_tc2_99 0x805FEC60 : { KEEP(*(.intvec_tc2_99)) } > pfls1
  .intvec_tc2_100 0x805FEC80 : { KEEP(*(.intvec_tc2_100)) } > pfls1
  .intvec_tc2_101 0x805FECA0 : { KEEP(*(.intvec_tc2_101)) } > pfls1
  .intvec_tc2_102 0x805FECC0 : { KEEP(*(.intvec_tc2_102)) } > pfls1
  .intvec_tc2_103 0x805FECE0 : { KEEP(*(.intvec_tc2_103)) } > pfls1
  .intvec_tc2_104 0x805FED00 : { KEEP(*(.intvec_tc2_104)) } > pfls1
  .intvec_tc2_105 0x805FED20 : { KEEP(*(.intvec_tc2_105)) } > pfls1
  .intvec_tc2_106 0x805FED40 : { KEEP(*(.intvec_tc2_106)) } > pfls1
  .intvec_tc2_107 0x805FED60 : { KEEP(*(.intvec_tc2_107)) } > pfls1
  .intvec_tc2_108 0x805FED80 : { KEEP(*(.intvec_tc2_108)) } > pfls1
  .intvec_tc2_109 0x805FEDA0 : { KEEP(*(.intvec_tc2_109)) } > pfls1
  .intvec_tc2_110 0x805FEDC0 : { KEEP(*(.intvec_tc2_110)) } > pfls1
  .intvec_tc2_111 0x805FEDE0 : { KEEP(*(.intvec_tc2_111)) } > pfls1
  .intvec_tc2_112 0x805FEE00 : { KEEP(*(.intvec_tc2_112)) } > pfls1
  .intvec_tc2_113 0x805FEE20 : { KEEP(*(.intvec_tc2_113)) } > pfls1
  .intvec_tc2_114 0x805FEE40 : { KEEP(*(.intvec_tc2_114)) } > pfls1
  .intvec_tc2_115 0x805FEE60 : { KEEP(*(.intvec_tc2_115)) } > pfls1
  .intvec_tc2_116 0x805FEE80 : { KEEP(*(.intvec_tc2_116)) } > pfls1
  .intvec_tc2_117 0x805FEEA0 : { KEEP(*(.intvec_tc2_117)) } > pfls1
  .intvec_tc2_118 0x805FEEC0 : { KEEP(*(.intvec_tc2_118)) } > pfls1
  .intvec_tc2_119 0x805FEEE0 : { KEEP(*(.intvec_tc2_119)) } > pfls1
  .intvec_tc2_120 0x805FEF00 : { KEEP(*(.intvec_tc2_120)) } > pfls1
  .intvec_tc2_121 0x805FEF20 : { KEEP(*(.intvec_tc2_121)) } > pfls1
  .intvec_tc2_122 0x805FEF40 : { KEEP(*(.intvec_tc2_122)) } > pfls1
  .intvec_tc2_123 0x805FEF60 : { KEEP(*(.intvec_tc2_123)) } > pfls1
  .intvec_tc2_124 0x805FEF80 : { KEEP(*(.intvec_tc2_124)) } > pfls1
  .intvec_tc2_125 0x805FEFA0 : { KEEP(*(.intvec_tc2_125)) } > pfls1
  .intvec_tc2_126 0x805FEFC0 : { KEEP(*(.intvec_tc2_126)) } > pfls1
  .intvec_tc2_127 0x805FEFE0 : { KEEP(*(.intvec_tc2_127)) } > pfls1
  .intvec_tc2_128 0x805FF000 : { KEEP(*(.intvec_tc2_128)) } > pfls1
  .intvec_tc2_129 0x805FF020 : { KEEP(*(.intvec_tc2_129)) } > pfls1
  .intvec_tc2_130 0x805FF040 : { KEEP(*(.intvec_tc2_130)) } > pfls1
  .intvec_tc2_131 0x805FF060 : { KEEP(*(.intvec_tc2_131)) } > pfls1
  .intvec_tc2_132 0x805FF080 : { KEEP(*(.intvec_tc2_132)) } > pfls1
  .intvec_tc2_133 0x805FF0A0 : { KEEP(*(.intvec_tc2_133)) } > pfls1
  .intvec_tc2_134 0x805FF0C0 : { KEEP(*(.intvec_tc2_134)) } > pfls1
  .intvec_tc2_135 0x805FF0E0 : { KEEP(*(.intvec_tc2_135)) } > pfls1
  .intvec_tc2_136 0x805FF100 : { KEEP(*(.intvec_tc2_136)) } > pfls1
  .intvec_tc2_137 0x805FF120 : { KEEP(*(.intvec_tc2_137)) } > pfls1
  .intvec_tc2_138 0x805FF140 : { KEEP(*(.intvec_tc2_138)) } > pfls1
  .intvec_tc2_139 0x805FF160 : { KEEP(*(.intvec_tc2_139)) } > pfls1
  .intvec_tc2_140 0x805FF180 : { KEEP(*(.intvec_tc2_140)) } > pfls1
  .intvec_tc2_141 0x805FF1A0 : { KEEP(*(.intvec_tc2_141)) } > pfls1
  .intvec_tc2_142 0x805FF1C0 : { KEEP(*(.intvec_tc2_142)) } > pfls1
  .intvec_tc2_143 0x805FF1E0 : { KEEP(*(.intvec_tc2_143)) } > pfls1
  .intvec_tc2_144 0x805FF200 : { KEEP(*(.intvec_tc2_144)) } > pfls1
  .intvec_tc2_145 0x805FF220 : { KEEP(*(.intvec_tc2_145)) } > pfls1
  .intvec_tc2_146 0x805FF240 : { KEEP(*(.intvec_tc2_146)) } > pfls1
  .intvec_tc2_147 0x805FF260 : { KEEP(*(.intvec_tc2_147)) } > pfls1
  .intvec_tc2_148 0x805FF280 : { KEEP(*(.intvec_tc2_148)) } > pfls1
  .intvec_tc2_149 0x805FF2A0 : { KEEP(*(.intvec_tc2_149)) } > pfls1
  .intvec_tc2_150 0x805FF2C0 : { KEEP(*(.intvec_tc2_150)) } > pfls1
  .intvec_tc2_151 0x805FF2E0 : { KEEP(*(.intvec_tc2_151)) } > pfls1
  .intvec_tc2_152 0x805FF300 : { KEEP(*(.intvec_tc2_152)) } > pfls1
  .intvec_tc2_153 0x805FF320 : { KEEP(*(.intvec_tc2_153)) } > pfls1
  .intvec_tc2_154 0x805FF340 : { KEEP(*(.intvec_tc2_154)) } > pfls1
  .intvec_tc2_155 0x805FF360 : { KEEP(*(.intvec_tc2_155)) } > pfls1
  .intvec_tc2_156 0x805FF380 : { KEEP(*(.intvec_tc2_156)) } > pfls1
  .intvec_tc2_157 0x805FF3A0 : { KEEP(*(.intvec_tc2_157)) } > pfls1
  .intvec_tc2_158 0x805FF3C0 : { KEEP(*(.intvec_tc2_158)) } > pfls1
  .intvec_tc2_159 0x805FF3E0 : { KEEP(*(.intvec_tc2_159)) } > pfls1
  .intvec_tc2_160 0x805FF400 : { KEEP(*(.intvec_tc2_160)) } > pfls1
  .intvec_tc2_161 0x805FF420 : { KEEP(*(.intvec_tc2_161)) } > pfls1
  .intvec_tc2_162 0x805FF440 : { KEEP(*(.intvec_tc2_162)) } > pfls1
  .intvec_tc2_163 0x805FF460 : { KEEP(*(.intvec_tc2_163)) } > pfls1
  .intvec_tc2_164 0x805FF480 : { KEEP(*(.intvec_tc2_164)) } > pfls1
  .intvec_tc2_165 0x805FF4A0 : { KEEP(*(.intvec_tc2_165)) } > pfls1
  .intvec_tc2_166 0x805FF4C0 : { KEEP(*(.intvec_tc2_166)) } > pfls1
  .intvec_tc2_167 0x805FF4E0 : { KEEP(*(.intvec_tc2_167)) } > pfls1
  .intvec_tc2_168 0x805FF500 : { KEEP(*(.intvec_tc2_168)) } > pfls1
  .intvec_tc2_169 0x805FF520 : { KEEP(*(.intvec_tc2_169)) } > pfls1
  .intvec_tc2_170 0x805FF540 : { KEEP(*(.intvec_tc2_170)) } > pfls1
  .intvec_tc2_171 0x805FF560 : { KEEP(*(.intvec_tc2_171)) } > pfls1
  .intvec_tc2_172 0x805FF580 : { KEEP(*(.intvec_tc2_172)) } > pfls1
  .intvec_tc2_173 0x805FF5A0 : { KEEP(*(.intvec_tc2_173)) } > pfls1
  .intvec_tc2_174 0x805FF5C0 : { KEEP(*(.intvec_tc2_174)) } > pfls1
  .intvec_tc2_175 0x805FF5E0 : { KEEP(*(.intvec_tc2_175)) } > pfls1
  .intvec_tc2_176 0x805FF600 : { KEEP(*(.intvec_tc2_176)) } > pfls1
  .intvec_tc2_177 0x805FF620 : { KEEP(*(.intvec_tc2_177)) } > pfls1
  .intvec_tc2_178 0x805FF640 : { KEEP(*(.intvec_tc2_178)) } > pfls1
  .intvec_tc2_179 0x805FF660 : { KEEP(*(.intvec_tc2_179)) } > pfls1
  .intvec_tc2_180 0x805FF680 : { KEEP(*(.intvec_tc2_180)) } > pfls1
  .intvec_tc2_181 0x805FF6A0 : { KEEP(*(.intvec_tc2_181)) } > pfls1
  .intvec_tc2_182 0x805FF6C0 : { KEEP(*(.intvec_tc2_182)) } > pfls1
  .intvec_tc2_183 0x805FF6E0 : { KEEP(*(.intvec_tc2_183)) } > pfls1
  .intvec_tc2_184 0x805FF700 : { KEEP(*(.intvec_tc2_184)) } > pfls1
  .intvec_tc2_185 0x805FF720 : { KEEP(*(.intvec_tc2_185)) } > pfls1
  .intvec_tc2_186 0x805FF740 : { KEEP(*(.intvec_tc2_186)) } > pfls1
  .intvec_tc2_187 0x805FF760 : { KEEP(*(.intvec_tc2_187)) } > pfls1
  .intvec_tc2_188 0x805FF780 : { KEEP(*(.intvec_tc2_188)) } > pfls1
  .intvec_tc2_189 0x805FF7A0 : { KEEP(*(.intvec_tc2_189)) } > pfls1
  .intvec_tc2_190 0x805FF7C0 : { KEEP(*(.intvec_tc2_190)) } > pfls1
  .intvec_tc2_191 0x805FF7E0 : { KEEP(*(.intvec_tc2_191)) } > pfls1
  .intvec_tc2_192 0x805FF800 : { KEEP(*(.intvec_tc2_192)) } > pfls1
  .intvec_tc2_193 0x805FF820 : { KEEP(*(.intvec_tc2_193)) } > pfls1
  .intvec_tc2_194 0x805FF840 : { KEEP(*(.intvec_tc2_194)) } > pfls1
  .intvec_tc2_195 0x805FF860 : { KEEP(*(.intvec_tc2_195)) } > pfls1
  .intvec_tc2_196 0x805FF880 : { KEEP(*(.intvec_tc2_196)) } > pfls1
  .intvec_tc2_197 0x805FF8A0 : { KEEP(*(.intvec_tc2_197)) } > pfls1
  .intvec_tc2_198 0x805FF8C0 : { KEEP(*(.intvec_tc2_198)) } > pfls1
  .intvec_tc2_199 0x805FF8E0 : { KEEP(*(.intvec_tc2_199)) } > pfls1
  .intvec_tc2_200 0x805FF900 : { KEEP(*(.intvec_tc2_200)) } > pfls1
  .intvec_tc2_201 0x805FF920 : { KEEP(*(.intvec_tc2_201)) } > pfls1
  .intvec_tc2_202 0x805FF940 : { KEEP(*(.intvec_tc2_202)) } > pfls1
  .intvec_tc2_203 0x805FF960 : { KEEP(*(.intvec_tc2_203)) } > pfls1
  .intvec_tc2_204 0x805FF980 : { KEEP(*(.intvec_tc2_204)) } > pfls1
  .intvec_tc2_205 0x805FF9A0 : { KEEP(*(.intvec_tc2_205)) } > pfls1
  .intvec_tc2_206 0x805FF9C0 : { KEEP(*(.intvec_tc2_206)) } > pfls1
  .intvec_tc2_207 0x805FF9E0 : { KEEP(*(.intvec_tc2_207)) } > pfls1
  .intvec_tc2_208 0x805FFA00 : { KEEP(*(.intvec_tc2_208)) } > pfls1
  .intvec_tc2_209 0x805FFA20 : { KEEP(*(.intvec_tc2_209)) } > pfls1
  .intvec_tc2_210 0x805FFA40 : { KEEP(*(.intvec_tc2_210)) } > pfls1
  .intvec_tc2_211 0x805FFA60 : { KEEP(*(.intvec_tc2_211)) } > pfls1
  .intvec_tc2_212 0x805FFA80 : { KEEP(*(.intvec_tc2_212)) } > pfls1
  .intvec_tc2_213 0x805FFAA0 : { KEEP(*(.intvec_tc2_213)) } > pfls1
  .intvec_tc2_214 0x805FFAC0 : { KEEP(*(.intvec_tc2_214)) } > pfls1
  .intvec_tc2_215 0x805FFAE0 : { KEEP(*(.intvec_tc2_215)) } > pfls1
  .intvec_tc2_216 0x805FFB00 : { KEEP(*(.intvec_tc2_216)) } > pfls1
  .intvec_tc2_217 0x805FFB20 : { KEEP(*(.intvec_tc2_217)) } > pfls1
  .intvec_tc2_218 0x805FFB40 : { KEEP(*(.intvec_tc2_218)) } > pfls1
  .intvec_tc2_219 0x805FFB60 : { KEEP(*(.intvec_tc2_219)) } > pfls1
  .intvec_tc2_220 0x805FFB80 : { KEEP(*(.intvec_tc2_220)) } > pfls1
  .intvec_tc2_221 0x805FFBA0 : { KEEP(*(.intvec_tc2_221)) } > pfls1
  .intvec_tc2_222 0x805FFBC0 : { KEEP(*(.intvec_tc2_222)) } > pfls1
  .intvec_tc2_223 0x805FFBE0 : { KEEP(*(.intvec_tc2_223)) } > pfls1
  .intvec_tc2_224 0x805FFC00 : { KEEP(*(.intvec_tc2_224)) } > pfls1
  .intvec_tc2_225 0x805FFC20 : { KEEP(*(.intvec_tc2_225)) } > pfls1
  .intvec_tc2_226 0x805FFC40 : { KEEP(*(.intvec_tc2_226)) } > pfls1
  .intvec_tc2_227 0x805FFC60 : { KEEP(*(.intvec_tc2_227)) } > pfls1
  .intvec_tc2_228 0x805FFC80 : { KEEP(*(.intvec_tc2_228)) } > pfls1
  .intvec_tc2_229 0x805FFCA0 : { KEEP(*(.intvec_tc2_229)) } > pfls1
  .intvec_tc2_230 0x805FFCC0 : { KEEP(*(.intvec_tc2_230)) } > pfls1
  .intvec_tc2_231 0x805FFCE0 : { KEEP(*(.intvec_tc2_231)) } > pfls1
  .intvec_tc2_232 0x805FFD00 : { KEEP(*(.intvec_tc2_232)) } > pfls1
  .intvec_tc2_233 0x805FFD20 : { KEEP(*(.intvec_tc2_233)) } > pfls1
  .intvec_tc2_234 0x805FFD40 : { KEEP(*(.intvec_tc2_234)) } > pfls1
  .intvec_tc2_235 0x805FFD60 : { KEEP(*(.intvec_tc2_235)) } > pfls1
  .intvec_tc2_236 0x805FFD80 : { KEEP(*(.intvec_tc2_236)) } > pfls1
  .intvec_tc2_237 0x805FFDA0 : { KEEP(*(.intvec_tc2_237)) } > pfls1
  .intvec_tc2_238 0x805FFDC0 : { KEEP(*(.intvec_tc2_238)) } > pfls1
  .intvec_tc2_239 0x805FFDE0 : { KEEP(*(.intvec_tc2_239)) } > pfls1
  .intvec_tc2_240 0x805FFE00 : { KEEP(*(.intvec_tc2_240)) } > pfls1
  .intvec_tc2_241 0x805FFE20 : { KEEP(*(.intvec_tc2_241)) } > pfls1
  .intvec_tc2_242 0x805FFE40 : { KEEP(*(.intvec_tc2_242)) } > pfls1
  .intvec_tc2_243 0x805FFE60 : { KEEP(*(.intvec_tc2_243)) } > pfls1
  .intvec_tc2_244 0x805FFE80 : { KEEP(*(.intvec_tc2_244)) } > pfls1
  .intvec_tc2_245 0x805FFEA0 : { KEEP(*(.intvec_tc2_245)) } > pfls1
  .intvec_tc2_246 0x805FFEC0 : { KEEP(*(.intvec_tc2_246)) } > pfls1
  .intvec_tc2_247 0x805FFEE0 : { KEEP(*(.intvec_tc2_247)) } > pfls1
  .intvec_tc2_248 0x805FFF00 : { KEEP(*(.intvec_tc2_248)) } > pfls1
  .intvec_tc2_249 0x805FFF20 : { KEEP(*(.intvec_tc2_249)) } > pfls1
  .intvec_tc2_250 0x805FFF40 : { KEEP(*(.intvec_tc2_250)) } > pfls1
  .intvec_tc2_251 0x805FFF60 : { KEEP(*(.intvec_tc2_251)) } > pfls1
  .intvec_tc2_252 0x805FFF80 : { KEEP(*(.intvec_tc2_252)) } > pfls1
  .intvec_tc2_253 0x805FFFA0 : { KEEP(*(.intvec_tc2_253)) } > pfls1
  .intvec_tc2_254 0x805FFFC0 : { KEEP(*(.intvec_tc2_254)) } > pfls1
  .intvec_tc2_255 0x805FFFE0 : { KEEP(*(.intvec_tc2_255)) } > pfls1

  /* Code + read-only data */
  .text 0x80000200 :
  {
    *(.text)
    *(.text.*)
    *(.callinfo)
    *(.callinfo.*)
    *(.rodata)
    *(.rodata.*)
  } > pfls0

  /* Initialized data: VMA in DSRAM0, LMA in PFlash0 (copied by startup C init) */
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
  } > dsram0_data AT > pfls0

  /* Zero-initialized data in DSRAM0 (cleared by startup C init) */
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
  } > dsram0_data

  /* C runtime copy/clear tables used by iLLD Ifx_Ssw_C_Init (GNU) */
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

  /* BMHD (boot mode header) images in UCB area */
  .bmhd_0_orig 0xAF400000 : { KEEP(*(.bmhd_0_orig)) } > ucb
  .bmhd_1_orig 0xAF400200 : { KEEP(*(.bmhd_1_orig)) } > ucb
  .bmhd_2_orig 0xAF400400 : { KEEP(*(.bmhd_2_orig)) } > ucb
  .bmhd_3_orig 0xAF400600 : { KEEP(*(.bmhd_3_orig)) } > ucb
  .bmhd_0_copy 0xAF401000 : { KEEP(*(.bmhd_0_copy)) } > ucb
  .bmhd_1_copy 0xAF401200 : { KEEP(*(.bmhd_1_copy)) } > ucb
  .bmhd_2_copy 0xAF401400 : { KEEP(*(.bmhd_2_copy)) } > ucb
  .bmhd_3_copy 0xAF401600 : { KEEP(*(.bmhd_3_copy)) } > ucb

  /* Discard host/DWARF sections not needed on target */
  /DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) }
}

/* Fixed addresses from Lcf_Tasking_Tricore_Tc.lsl */
__START0 = 0xA0000000;
__START1 = 0xA0300200;
__START2 = 0xA0300220;
__IF_CONST = 0x80000020;
_lc_u_int_tab = 0x802FE000;
__INTTAB_CPU0 = 0x802FE000;
__INTTAB_CPU1 = 0x805FC000;
__INTTAB_CPU2 = 0x805FE000;
__TRAPTAB_CPU0 = 0x80000100;
__TRAPTAB_CPU1 = 0x80300000;
__TRAPTAB_CPU2 = 0x80300100;
__ENABLE_INDIVIDUAL_C_INIT_CPU0 = 0;
__ENABLE_INDIVIDUAL_C_INIT_CPU1 = 0;
__ENABLE_INDIVIDUAL_C_INIT_CPU2 = 0;
__HEAP = 0x70000000 + 0x37E00;
__HEAP_END = 0x70000000 + 0x38E00;

/* CPU0 stacks / CSA (DSRAM0 top): USTACK 2K, ISTACK 1K, CSA 8K, 256B gaps */
__USTACK0 = 0x70000000 + 0x38E00 + 0x800;
__ISTACK0 = 0x70000000 + 0x39700 + 0x400;
__CSA0 = 0x70000000 + 0x39C00;
__CSA0_END = 0x70000000 + 0x3BC00;
/* CPU1 (DSRAM1 top, same offsets) */
__USTACK1 = 0x60000000 + 0x38E00 + 0x800;
__ISTACK1 = 0x60000000 + 0x39700 + 0x400;
__CSA1 = 0x60000000 + 0x39C00;
__CSA1_END = 0x60000000 + 0x3BC00;
/* CPU2 (DSRAM2 96K top: CSA 8K, ISTACK 1K, USTACK 2K) */
__USTACK2 = 0x50000000 + 0x14E00 + 0x800;
__ISTACK2 = 0x50000000 + 0x15700 + 0x400;
__CSA2 = 0x50000000 + 0x15C00;
__CSA2_END = 0x50000000 + 0x17C00;

/* Small-data base registers (unused with default -msmall-data=0, valid addresses) */
__A0_MEM = 0x70008000;
__A1_MEM = 0x80008000;
__A8_MEM = 0x80008000;
__A9_MEM = 0x90008000;
_SMALL_DATA_ = __A0_MEM;
_LITERAL_DATA_ = __A1_MEM;
_A8_DATA_ = __A8_MEM;
_A9_DATA_ = __A9_MEM;
