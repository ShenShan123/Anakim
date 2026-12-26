* Adapted from Analog Circuits SKY130. analogtobi_0810, core. See docs/blocks.md.
.subckt blk_at_0810 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}2 n10 vclk2 n16 vss ${nmos} ${width}
${prefix}3 n12 n16 ib1 vss ${nmos} ${width}
${prefix}4 n13 vss ib1 vss ${nmos} ${width}
${prefix}5 vout1 vb2 n14 vss ${nmos} ${width}
${prefix}6 n11 vb2 n15 vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n15 n11 vss vss ${nmos} ${width}
C9 n16 n10 1p
C10 n16 vout1 1p
${prefix}11 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}13 vout1 vb1 n12 vdd ${pmos} ${mir}
${prefix}14 n11 vb1 n13 vdd ${pmos} ${mir}
.ends blk_at_0810
