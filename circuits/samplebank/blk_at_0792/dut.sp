* Adapted from Analog Circuits SKY130. analogtobi_0792, core. See docs/blocks.md.
.subckt blk_at_0792 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
C1 n12 vin1 1p
C2 n14 n16 1p
C3 n11 n10 1p
C4 n12 vout1 1p
${prefix}5 n16 vclk2 vout1 vss ${nmos} ${width}
${prefix}6 n12 vclk1 n14 vss ${nmos} ${width}
${prefix}7 n11 vclk2 n12 vss ${nmos} ${width}
${prefix}8 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}9 n16 vclk1 vss vss ${nmos} ${width}
${prefix}10 n14 vclk2 vss vss ${nmos} ${width}
${prefix}11 n11 vclk1 vss vss ${nmos} ${width}
${prefix}12 n10 vclk2 vss vss ${nmos} ${width}
${prefix}13 n15 n12 ib1 vss ${nmos} ${width}
${prefix}14 n17 vss ib1 vss ${nmos} ${width}
${prefix}15 vout1 vb2 n18 vss ${nmos} ${width}
${prefix}16 n13 vb2 n19 vss ${nmos} ${width}
${prefix}17 n18 n13 vss vss ${nmos} ${width}
${prefix}18 n19 n13 vss vss ${nmos} ${width}
${prefix}19 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}20 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}21 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}22 n13 vb1 n17 vdd ${pmos} ${mir}
.ends blk_at_0792
