* Adapted from Analog Circuits SKY130. analogtobi_0762, core. See docs/blocks.md.
.subckt blk_at_0762 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
C1 n18 n17 1p
C2 vout1 n14 1p
${prefix}3 n17 vclk1 vss vss ${nmos} ${width}
${prefix}4 n14 vclk2 n17 vss ${nmos} ${width}
${prefix}5 n18 vclk1 vin1 vss ${nmos} ${width}
${prefix}6 vout1 vclk2 n18 vss ${nmos} ${width}
${prefix}7 n11 n14 ib1 n15 ${nmos} ${width}
${prefix}8 n12 vss ib1 n15 ${nmos} ${width}
${prefix}9 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}10 n10 vb1 n16 vss ${nmos} ${width}
${prefix}11 n13 n10 vss vss ${nmos} ${width}
${prefix}12 n16 n10 vss vss ${nmos} ${width}
${prefix}13 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb2 n12 vdd ${pmos} ${mir}
${prefix}16 vout1 vb2 n11 vdd ${pmos} ${mir}
.ends blk_at_0762
