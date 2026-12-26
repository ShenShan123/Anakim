* Adapted from Analog Circuits SKY130. analogtobi_0759, core. See docs/blocks.md.
.subckt blk_at_0759 ib1 vb1 vclk1 vdd vin1 vout1 vss
${prefix}1 n11 n9 n13 vdd ${pmos} ${mir}
${prefix}2 n9 n9 n10 vdd ${pmos} ${mir}
${prefix}3 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n7 vclk1 n12 vss ${nmos} ${width}
${prefix}6 vout1 vclk1 vin1 vss ${nmos} ${width}
${prefix}7 n12 ib1 vss vss ${nmos} ${width}
${prefix}8 vdd n11 n12 vss ${nmos} ${width}
${prefix}9 ib1 ib1 vss vss ${nmos} ${width}
${prefix}10 n8 ib1 vss vss ${nmos} ${width}
${prefix}11 n14 n7 n8 vss ${nmos} ${width}
${prefix}12 n15 vss n8 vss ${nmos} ${width}
${prefix}13 n11 vb1 n14 vss ${nmos} ${width}
${prefix}14 n9 vb1 n15 vss ${nmos} ${width}
C15 vout1 n12 1p
C16 n7 vout1 1p
.ends blk_at_0759
