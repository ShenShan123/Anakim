* Adapted from Analog Circuits SKY130. analogtobi_3330, core. See docs/blocks.md.
.subckt blk_at_3330 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n10 vss ${nmos} ${width}
${prefix}2 n7 n13 n10 vss ${nmos} ${width}
${prefix}3 n10 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vss vss ${nmos} ${width}
${prefix}8 n14 n9 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}17 n12 vclk2 n13 vss ${nmos} ${width}
${prefix}18 n12 vclk1 vss vss ${nmos} ${width}
${prefix}19 n11 vclk2 vss vss ${nmos} ${width}
C20 n13 vout1 1p
C21 n12 n11 1p
.ends blk_at_3330
