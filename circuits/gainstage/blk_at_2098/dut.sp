* Adapted from Analog Circuits SKY130. analogtobi_2098, core. See docs/blocks.md.
.subckt blk_at_2098 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n13 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n14 vin2 n12 n15 ${pmos} ${mir}
${prefix}7 n13 vin1 n12 n15 ${pmos} ${mir}
C8 vout1 n14 1p
${prefix}9 n10 n11 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n8 n11 vss ${nmos} ${width}
${prefix}12 n9 n6 n7 vss ${nmos} ${width}
${prefix}13 n8 n8 n7 vss ${nmos} ${width}
${prefix}14 n6 n6 n9 vss ${nmos} ${width}
${prefix}15 n11 n11 vss vss ${nmos} ${width}
${prefix}16 vb1 n9 vss vss ${nmos} ${width}
${prefix}17 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2098
