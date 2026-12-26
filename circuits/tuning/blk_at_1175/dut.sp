* Adapted from Analog Circuits SKY130. analogtobi_1175, core. See docs/blocks.md.
.subckt blk_at_1175 vb1 vcont1 vdd vout1 vout2 vss
${prefix}1 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 vout1 vdd vdd ${pmos} ${mir}
L3 n6 vout1 1u
L4 vout2 n6 1u
C5 vcont1 vout1 1p
C6 vcont1 vout2 1p
${prefix}7 n7 vb1 vss vss ${nmos} ${width}
${prefix}8 vout1 vout2 n7 vss ${nmos} ${width}
${prefix}9 vout2 vout1 n7 vss ${nmos} ${width}
.ends blk_at_1175
