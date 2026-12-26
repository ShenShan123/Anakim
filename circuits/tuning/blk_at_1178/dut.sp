* Adapted from Analog Circuits SKY130. analogtobi_1178, core. See docs/blocks.md.
.subckt blk_at_1178 ib1 vcont1 vdd vout1 vout2 vss
L1 ib1 vout1 1u
L2 vout2 n7 1u
L3 vout1 n6 1u
L4 ib1 vout2 1u
${prefix}5 vout2 vout1 vss vss ${nmos} ${width}
${prefix}6 vout1 vout2 vss vss ${nmos} ${width}
${prefix}7 vcont1 n7 vcont1 vdd ${pmos} ${mir}
${prefix}8 vcont1 n6 vcont1 vdd ${pmos} ${mir}
.ends blk_at_1178
