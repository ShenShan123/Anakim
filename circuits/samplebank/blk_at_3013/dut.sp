* Adapted from Analog Circuits SKY130. analogtobi_3013, core. See docs/blocks.md.
.subckt blk_at_3013 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n10 n11 n14 ${pmos} ${mir}
${prefix}7 n12 vss n11 n14 ${pmos} ${mir}
C8 vout1 n13 1p
${prefix}9 n7 n8 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vdd vdd ${pmos} ${mir}
R11 n6 vss 10k
R12 vdd n8 10k
${prefix}13 n8 n8 n6 vss ${nmos} ${width}
${prefix}14 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}15 n9 vclk2 n10 vss ${nmos} ${width}
C16 n10 vout1 1p
C17 n9 vss 1p
.ends blk_at_3013
