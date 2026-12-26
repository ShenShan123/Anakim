* Adapted from Analog Circuits SKY130. analogtobi_0804, core. See docs/blocks.md.
.subckt blk_at_0804 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 vclk1 n12 vss ${nmos} ${width}
${prefix}2 n13 vclk2 n11 vss ${nmos} ${width}
${prefix}3 n19 vclk1 vout1 vss ${nmos} ${width}
${prefix}4 vin1 vclk2 n10 vss ${nmos} ${width}
${prefix}5 n15 n12 ib1 vss ${nmos} ${width}
${prefix}6 n16 vss ib1 vss ${nmos} ${width}
${prefix}7 n19 vb2 n17 vss ${nmos} ${width}
${prefix}8 n14 vb2 n18 vss ${nmos} ${width}
${prefix}9 n10 vclk1 vss vss ${nmos} ${width}
${prefix}10 n17 n14 vss vss ${nmos} ${width}
${prefix}11 n18 n14 vss vss ${nmos} ${width}
${prefix}12 n11 vclk1 vss vss ${nmos} ${width}
${prefix}13 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}15 n19 vb1 n15 vdd ${pmos} ${mir}
${prefix}16 n14 vb1 n16 vdd ${pmos} ${mir}
C17 n19 n13 1p
C18 n12 n11 1p
C19 n11 n10 1p
C20 n12 n19 1p
.ends blk_at_0804
