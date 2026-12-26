* Adapted from Analog Circuits SKY130. analogtobi_1124, core. See docs/blocks.md.
.subckt blk_at_1124 vcont1 vcont2 vdd vout1 vout2 vout3 vout4 vss
${prefix}1 vout4 vout3 n8 n10 ${nmos} ${width}
${prefix}2 vout3 vout4 n8 n12 ${nmos} ${width}
${prefix}3 vout2 vout1 n8 n11 ${nmos} ${width}
${prefix}4 vout1 vout2 n8 n13 ${nmos} ${width}
C5 n10 vout1 1p
C6 n12 vout2 1p
C7 n11 vout4 1p
C8 n13 vout3 1p
C9 n9 n8 1p
C10 vcont2 vout3 1p
C11 vcont1 vout1 1p
C12 vcont2 vout4 1p
C13 vcont1 vout2 1p
${prefix}14 vout4 vout3 n9 vdd ${pmos} ${mir}
${prefix}15 vout3 vout4 n9 vdd ${pmos} ${mir}
${prefix}16 vout2 vout1 n9 vdd ${pmos} ${mir}
${prefix}17 vout1 vout2 n9 vdd ${pmos} ${mir}
R18 n10 vss 10k
R19 n12 vss 10k
R20 n13 vss 10k
R21 n11 vss 10k
R22 n8 vss 10k
R23 vdd n9 10k
L24 vout3 vout4 1u
L25 vout1 vout2 1u
.ends blk_at_1124
