* Adapted from Analog Circuits SKY130. analogtobi_3108, core. See docs/blocks.md.
.subckt blk_at_3108 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n9 n7 vss ${nmos} ${width}
${prefix}2 vout1 n9 n8 vss ${nmos} ${width}
${prefix}3 n8 n13 vss vss ${nmos} ${width}
${prefix}4 n7 n13 vss vss ${nmos} ${width}
${prefix}5 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n12 n12 n14 ${pmos} ${mir}
${prefix}7 n13 vss n12 n14 ${pmos} ${mir}
${prefix}8 n16 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n9 n16 vss ${nmos} ${width}
${prefix}10 n9 n10 vdd vdd ${pmos} ${mir}
R11 vdd n15 10k
R12 n10 vss 10k
${prefix}13 n10 n10 n15 vdd ${pmos} ${mir}
${prefix}14 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}15 n11 vclk2 n12 vss ${nmos} ${width}
C16 n12 vout1 1p
C17 n11 vss 1p
.ends blk_at_3108
