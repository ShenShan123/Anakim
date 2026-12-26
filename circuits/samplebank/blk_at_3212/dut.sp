* Adapted from Analog Circuits SKY130. analogtobi_3212, core. See docs/blocks.md.
.subckt blk_at_3212 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n11 vss n10 vss ${nmos} ${width}
${prefix}4 n9 n14 n10 vss ${nmos} ${width}
${prefix}5 n10 n7 vss vss ${nmos} ${width}
${prefix}6 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}17 n13 vclk2 n14 vss ${nmos} ${width}
${prefix}18 n13 vclk1 vss vss ${nmos} ${width}
${prefix}19 n12 vclk2 vss vss ${nmos} ${width}
C20 n14 vout1 1p
C21 n13 n12 1p
.ends blk_at_3212
