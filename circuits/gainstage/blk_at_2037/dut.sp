* Adapted from Analog Circuits SKY130. analogtobi_2037, core. See docs/blocks.md.
.subckt blk_at_2037 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n6 vin1 n12 vss ${nmos} ${width}
${prefix}3 n8 vin2 n12 vss ${nmos} ${width}
${prefix}4 n12 n9 vss vss ${nmos} ${width}
${prefix}5 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n6 vdd vdd ${pmos} ${mir}
C8 vout1 n6 1p
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 vss vss ${nmos} ${width}
${prefix}12 n11 n7 vss vss ${nmos} ${width}
${prefix}13 n10 vb1 n11 vss ${nmos} ${width}
${prefix}14 vb1 vb1 vss vss ${nmos} ${width}
${prefix}15 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 n10 vdd vdd ${pmos} ${mir}
.ends blk_at_2037
