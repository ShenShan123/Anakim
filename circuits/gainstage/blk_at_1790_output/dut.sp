* Adapted from Analog Circuits SKY130. analogtobi_1790, output. See docs/blocks.md.
.subckt blk_at_1790_output vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n19 n16 vss vss ${nmos} ${width}
${prefix}2 n17 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n14 n19 vss ${nmos} ${width}
${prefix}4 n10 n14 n17 vss ${nmos} ${width}
${prefix}5 n20 vin1 n13 vss ${nmos} ${width}
${prefix}6 n18 vin2 n13 vss ${nmos} ${width}
${prefix}7 n13 vb2 vss vss ${nmos} ${width}
${prefix}8 n16 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 n10 vb3 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n14 vss vss ${nmos} ${width}
${prefix}13 n14 n14 n21 vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n15 vb4 vss vss ${nmos} ${width}
${prefix}16 n12 vb4 vss vss ${nmos} ${width}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n15 vdd vdd ${pmos} ${mir}
R19 vb4 n12 10k
${prefix}20 vss n9 vout1 vss ${nmos} ${width}
${prefix}21 n9 n11 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n11 vss vss ${nmos} ${width}
${prefix}23 vdd n9 vout1 vdd ${pmos} ${mir}
R24 n10 n11 10k
R25 n11 n9 10k
R26 n9 vout1 10k
.ends blk_at_1790_output
