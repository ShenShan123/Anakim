* Adapted from Analog Circuits SKY130. analogtobi_3093, core. See docs/blocks.md.
.subckt blk_at_3093 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n15 n14 n13 vss ${nmos} ${width}
${prefix}3 n13 vb1 vss vss ${nmos} ${width}
${prefix}4 n15 n11 n9 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n8 vdd ${pmos} ${mir}
${prefix}6 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n12 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
R11 n10 vss 10k
R12 vdd n12 10k
${prefix}13 n12 n12 n10 vss ${nmos} ${width}
${prefix}14 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}15 n13 vclk2 n14 vss ${nmos} ${width}
C16 n14 vout1 1p
C17 n13 vss 1p
.ends blk_at_3093
