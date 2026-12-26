* Adapted from Analog Circuits SKY130. analogtobi_0762, clock. See docs/blocks.md.
.subckt blk_at_0762_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
C1 n20 n19 1p
C2 vout1 n16 1p
${prefix}3 n19 n21 vss vss ${nmos} ${width}
${prefix}4 n16 n22 n19 vss ${nmos} ${width}
${prefix}5 n20 n21 vin1 vss ${nmos} ${width}
${prefix}6 vout1 n22 n20 vss ${nmos} ${width}
${prefix}7 n13 n16 ib1 n17 ${nmos} ${width}
${prefix}8 n14 vss ib1 n17 ${nmos} ${width}
${prefix}9 vout1 vb1 n15 vss ${nmos} ${width}
${prefix}10 n12 vb1 n18 vss ${nmos} ${width}
${prefix}11 n15 n12 vss vss ${nmos} ${width}
${prefix}12 n18 n12 vss vss ${nmos} ${width}
${prefix}13 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb2 n14 vdd ${pmos} ${mir}
${prefix}16 vout1 vb2 n13 vdd ${pmos} ${mir}
${prefix}17 vss n10 n21 vss ${nmos} ${width}
${prefix}18 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vclk1 vss vss ${nmos} ${width}
${prefix}20 vdd n10 n21 vdd ${pmos} ${mir}
${prefix}21 vss n11 n22 vss ${nmos} ${width}
${prefix}22 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}23 n11 vclk2 vss vss ${nmos} ${width}
${prefix}24 vdd n11 n22 vdd ${pmos} ${mir}
.ends blk_at_0762_clock
