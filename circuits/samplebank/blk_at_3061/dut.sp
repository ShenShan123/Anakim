* Adapted from Analog Circuits SKY130. analogtobi_3061, core. See docs/blocks.md.
.subckt blk_at_3061 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n15 vss vss ${nmos} ${width}
${prefix}3 vout1 n15 n11 n16 ${pmos} ${mir}
${prefix}4 n15 vss n11 n16 ${pmos} ${mir}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n13 vss vss ${nmos} ${width}
${prefix}7 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n9 n13 vss ${nmos} ${width}
${prefix}9 n10 n7 n8 vss ${nmos} ${width}
${prefix}10 n9 n9 n8 vss ${nmos} ${width}
${prefix}11 n7 n7 n10 vss ${nmos} ${width}
${prefix}12 n13 n13 vss vss ${nmos} ${width}
${prefix}13 vb1 n10 vss vss ${nmos} ${width}
${prefix}14 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}19 n14 vclk2 n15 vss ${nmos} ${width}
C20 n15 vout1 1p
C21 n14 vss 1p
.ends blk_at_3061
