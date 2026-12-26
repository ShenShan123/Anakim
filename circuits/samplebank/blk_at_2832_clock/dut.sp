* Adapted from Analog Circuits SKY130. analogtobi_2832, clock. See docs/blocks.md.
.subckt blk_at_2832_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n11 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n17 n11 vss ${nmos} ${width}
${prefix}15 n11 n18 n12 vss ${nmos} ${width}
C16 n12 vout1 1p
C17 n11 vss 1p
${prefix}18 vss n7 n17 vss ${nmos} ${width}
${prefix}19 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n7 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}22 vss n8 n18 vss ${nmos} ${width}
${prefix}23 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_2832_clock
