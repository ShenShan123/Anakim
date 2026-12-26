* Adapted from Analog Circuits SKY130. analogtobi_0799, clock. See docs/blocks.md.
.subckt blk_at_0799_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
C1 n13 n18 1p
C2 n12 vin1 1p
C3 n13 n17 1p
C4 n12 vout1 1p
${prefix}5 n18 n22 vout1 vss ${nmos} ${width}
${prefix}6 n13 n22 n12 vss ${nmos} ${width}
${prefix}7 vin1 n21 n17 vss ${nmos} ${width}
${prefix}8 n18 n21 vss vss ${nmos} ${width}
${prefix}9 n13 n21 vss vss ${nmos} ${width}
${prefix}10 n17 n22 vss vss ${nmos} ${width}
${prefix}11 n20 n12 ib1 vss ${nmos} ${width}
${prefix}12 n14 vss ib1 vss ${nmos} ${width}
${prefix}13 vout1 vb2 n15 vss ${nmos} ${width}
${prefix}14 n19 vb2 n16 vss ${nmos} ${width}
${prefix}15 n15 n19 vss vss ${nmos} ${width}
${prefix}16 n16 n19 vss vss ${nmos} ${width}
${prefix}17 n20 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}19 vout1 vb1 n20 vdd ${pmos} ${mir}
${prefix}20 n19 vb1 n14 vdd ${pmos} ${mir}
${prefix}21 vss n10 n21 vss ${nmos} ${width}
${prefix}22 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n10 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n10 n21 vdd ${pmos} ${mir}
${prefix}25 vss n11 n22 vss ${nmos} ${width}
${prefix}26 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n11 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n11 n22 vdd ${pmos} ${mir}
.ends blk_at_0799_clock
