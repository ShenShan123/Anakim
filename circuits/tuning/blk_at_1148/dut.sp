* Adapted from Analog Circuits SKY130. analogtobi_1148, core. See docs/blocks.md.
.subckt blk_at_1148 vcont1 vdd vout1 vout2 vss
L1 vout1 vout2 1u
C2 vout2 vcont1 1p
C3 vout1 vcont1 1p
${prefix}4 vout1 vout2 n5 vss ${nmos} ${width}
R5 n5 vss 10k
${prefix}6 vdd vout1 vout2 vdd ${pmos} ${mir}
.ends blk_at_1148
