* Adapted from Analog Circuits SKY130. analogtobi_2972, clock. See docs/blocks.md.
.subckt blk_at_2972_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n10 vss n16 vss ${nmos} ${width}
${prefix}3 n11 n15 n16 vss ${nmos} ${width}
${prefix}4 n16 n12 vss vss ${nmos} ${width}
${prefix}5 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
C8 vout1 n10 1p
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 n17 vss vss ${nmos} ${width}
${prefix}11 n17 n17 vss vss ${nmos} ${width}
${prefix}12 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb2 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 n18 n14 vss ${nmos} ${width}
${prefix}20 n14 n19 n15 vss ${nmos} ${width}
C21 n15 vout1 1p
C22 n14 vss 1p
${prefix}23 vss n8 n18 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}27 vss n9 n19 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_2972_clock
