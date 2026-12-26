* Adapted from Analog Circuits SKY130. analogtobi_2108, core. See docs/blocks.md.
.subckt blk_at_2108 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n12 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n13 vin2 n11 n14 ${pmos} ${mir}
${prefix}7 n12 vin1 n11 n14 ${pmos} ${mir}
C8 vout1 n13 1p
${prefix}9 n8 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n10 n7 vss vss ${nmos} ${width}
${prefix}15 n9 vb2 n10 vss ${nmos} ${width}
${prefix}16 vb2 vb2 vss vss ${nmos} ${width}
${prefix}17 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_2108
