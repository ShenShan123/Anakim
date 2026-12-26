* Adapted from Analog Circuits SKY130. analogtobi_1802, output. See docs/blocks.md.
.subckt blk_at_1802_output vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n20 vin2 n15 n17 ${pmos} ${mir}
${prefix}2 n21 vin1 n15 n17 ${pmos} ${mir}
${prefix}3 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 n10 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n13 n21 vss ${nmos} ${width}
${prefix}11 n10 n13 n20 vss ${nmos} ${width}
${prefix}12 n22 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n22 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb4 vss vss ${nmos} ${width}
${prefix}16 n12 vb4 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n14 vdd vdd ${pmos} ${mir}
R19 vb4 n12 10k
${prefix}20 vss n9 vout1 vss ${nmos} ${width}
${prefix}21 n9 n11 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n11 vss vss ${nmos} ${width}
${prefix}23 vdd n9 vout1 vdd ${pmos} ${mir}
R24 n10 n11 10k
R25 n11 n9 10k
R26 n9 vout1 10k
.ends blk_at_1802_output
