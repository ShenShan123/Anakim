* Adapted from Analog Circuits SKY130. analogtobi_1801, core. See docs/blocks.md.
.subckt blk_at_1801 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n16 vin2 n11 n13 ${pmos} ${mir}
${prefix}2 n17 vin1 n11 n13 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb3 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n14 vdd ${pmos} ${mir}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n17 vb2 vss vss ${nmos} ${width}
${prefix}9 n16 vb2 vss vss ${nmos} ${width}
${prefix}10 n12 n9 n17 vss ${nmos} ${width}
${prefix}11 vout1 n9 n16 vss ${nmos} ${width}
${prefix}12 n18 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n18 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n10 vdd vdd ${pmos} ${mir}
.ends blk_at_1801
