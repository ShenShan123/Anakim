* Adapted from Analog Circuits SKY130. analogtobi_0799, core. See docs/blocks.md.
.subckt blk_at_0799 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
C1 n11 n16 1p
C2 n10 vin1 1p
C3 n11 n15 1p
C4 n10 vout1 1p
${prefix}5 n16 vclk2 vout1 vss ${nmos} ${width}
${prefix}6 n11 vclk2 n10 vss ${nmos} ${width}
${prefix}7 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}8 n16 vclk1 vss vss ${nmos} ${width}
${prefix}9 n11 vclk1 vss vss ${nmos} ${width}
${prefix}10 n15 vclk2 vss vss ${nmos} ${width}
${prefix}11 n18 n10 ib1 vss ${nmos} ${width}
${prefix}12 n12 vss ib1 vss ${nmos} ${width}
${prefix}13 vout1 vb2 n13 vss ${nmos} ${width}
${prefix}14 n17 vb2 n14 vss ${nmos} ${width}
${prefix}15 n13 n17 vss vss ${nmos} ${width}
${prefix}16 n14 n17 vss vss ${nmos} ${width}
${prefix}17 n18 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}19 vout1 vb1 n18 vdd ${pmos} ${mir}
${prefix}20 n17 vb1 n12 vdd ${pmos} ${mir}
.ends blk_at_0799
