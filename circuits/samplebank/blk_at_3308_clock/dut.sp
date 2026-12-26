* Adapted from Analog Circuits SKY130. analogtobi_3308, clock. See docs/blocks.md.
.subckt blk_at_3308_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 vb1 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vss vss ${nmos} ${width}
${prefix}7 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 vb2 vss vss ${nmos} ${width}
${prefix}9 vb2 vb2 vss vss ${nmos} ${width}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 vb2 n11 vdd vdd ${pmos} ${mir}
${prefix}12 vin1 n16 n13 vss ${nmos} ${width}
${prefix}13 n14 n17 n15 vss ${nmos} ${width}
${prefix}14 n14 n16 vss vss ${nmos} ${width}
${prefix}15 n13 n17 vss vss ${nmos} ${width}
C16 n15 vout1 1p
C17 n14 n13 1p
${prefix}18 vss n8 n16 vss ${nmos} ${width}
${prefix}19 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n8 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n8 n16 vdd ${pmos} ${mir}
${prefix}22 vss n9 n17 vss ${nmos} ${width}
${prefix}23 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n9 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n9 n17 vdd ${pmos} ${mir}
.ends blk_at_3308_clock
