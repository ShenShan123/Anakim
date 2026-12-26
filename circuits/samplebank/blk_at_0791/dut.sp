* Adapted from Analog Circuits SKY130. analogtobi_0791, core. See docs/blocks.md.
.subckt blk_at_0791 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vin2 vin3 vout1 vss
${prefix}1 n14 vclk2 n16 vss ${nmos} ${width}
${prefix}2 vin3 vclk1 n12 vss ${nmos} ${width}
${prefix}3 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}4 vin2 vclk1 n13 vss ${nmos} ${width}
${prefix}5 n15 vclk1 vss vss ${nmos} ${width}
${prefix}6 n13 vclk2 vss vss ${nmos} ${width}
${prefix}7 n14 vclk1 vss vss ${nmos} ${width}
${prefix}8 n12 vclk2 vss vss ${nmos} ${width}
${prefix}9 n18 n16 ib1 vss ${nmos} ${width}
${prefix}10 n19 vss ib1 vss ${nmos} ${width}
${prefix}11 vout1 vb2 n20 vss ${nmos} ${width}
${prefix}12 n17 vb2 n21 vss ${nmos} ${width}
${prefix}13 n20 n17 vss vss ${nmos} ${width}
${prefix}14 n21 n17 vss vss ${nmos} ${width}
${prefix}15 n18 vb3 vdd vdd ${pmos} ${mir}
${prefix}16 n19 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 vout1 vb1 n18 vdd ${pmos} ${mir}
${prefix}18 n17 vb1 n19 vdd ${pmos} ${mir}
C19 n16 vout1 1p
C20 n14 n12 1p
C21 n15 n13 1p
C22 n16 vin1 1p
.ends blk_at_0791
