* Adapted from Analog Circuits SKY130. analogtobi_1190, core. See docs/blocks.md.
.subckt blk_at_1190 vcont1 vdd vout1 vout2 vss
L1 n7 n6 1u
L2 n8 vss 1u
L3 n5 n9 1u
L4 n12 n9 1u
L5 n10 vdd 1u
${prefix}6 n12 n5 n10 vdd ${pmos} ${mir}
${prefix}7 n7 n5 vss vss ${nmos} ${width}
${prefix}8 n6 n12 vss vss ${nmos} ${width}
${prefix}9 n5 n12 n8 vss ${nmos} ${width}
C10 n6 vout2 1p
C11 n7 vout1 1p
C12 n11 n5 1p
C13 n11 n12 1p
C14 vss n5 1p
C15 n12 vss 1p
R16 vcont1 n11 10k
.ends blk_at_1190
