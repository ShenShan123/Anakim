* Adapted from Analog Circuits SKY130. analogtobi_2872, core. See docs/blocks.md.
.subckt blk_at_2872 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n10 n11 n12 vss ${nmos} ${width}
${prefix}3 n12 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 vb1 n16 vss vss ${nmos} ${width}
${prefix}10 n16 n16 vss vss ${nmos} ${width}
${prefix}11 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n9 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}19 n10 vclk2 n11 vss ${nmos} ${width}
C20 n11 vout1 1p
C21 n10 vss 1p
.ends blk_at_2872
