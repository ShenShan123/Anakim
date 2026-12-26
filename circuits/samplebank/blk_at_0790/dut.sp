* Adapted from Analog Circuits SKY130. analogtobi_0790, core. See docs/blocks.md.
.subckt blk_at_0790 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 vclk2 n12 vss ${nmos} ${width}
${prefix}2 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}3 n11 vclk1 vss vss ${nmos} ${width}
${prefix}4 n10 vclk2 vss vss ${nmos} ${width}
${prefix}5 n14 n12 ib1 vss ${nmos} ${width}
${prefix}6 n15 vss ib1 vss ${nmos} ${width}
${prefix}7 vout1 vb2 n17 vss ${nmos} ${width}
${prefix}8 n13 vb2 n16 vss ${nmos} ${width}
${prefix}9 n17 n13 vss vss ${nmos} ${width}
${prefix}10 n16 n13 vss vss ${nmos} ${width}
C11 n12 vout1 1p
C12 n11 n10 1p
${prefix}13 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}15 vout1 vb1 n14 vdd ${pmos} ${mir}
${prefix}16 n13 vb1 n15 vdd ${pmos} ${mir}
.ends blk_at_0790
