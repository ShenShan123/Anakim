* Adapted from Analog Circuits SKY130. analogtobi_1802, core. See docs/blocks.md.
.subckt blk_at_1802 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n17 vin2 n12 n14 ${pmos} ${mir}
${prefix}2 n18 vin1 n12 n14 ${pmos} ${mir}
${prefix}3 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n15 vdd ${pmos} ${mir}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 vb2 vss vss ${nmos} ${width}
${prefix}9 n17 vb2 vss vss ${nmos} ${width}
${prefix}10 n13 n10 n18 vss ${nmos} ${width}
${prefix}11 vout1 n10 n17 vss ${nmos} ${width}
${prefix}12 n19 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n19 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb4 vss vss ${nmos} ${width}
${prefix}16 n9 vb4 vss vss ${nmos} ${width}
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n11 vdd vdd ${pmos} ${mir}
R19 vb4 n9 10k
.ends blk_at_1802
