* Adapted from Analog Circuits SKY130. analogtobi_1805, output. See docs/blocks.md.
.subckt blk_at_1805_output vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n19 vin2 n14 n16 ${pmos} ${mir}
${prefix}2 n20 vin1 n14 n16 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb3 n18 vdd ${pmos} ${mir}
${prefix}5 n10 vb3 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 vb2 vss vss ${nmos} ${width}
${prefix}9 n19 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n12 n20 vss ${nmos} ${width}
${prefix}11 n10 n12 n19 vss ${nmos} ${width}
${prefix}12 n21 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n21 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n13 n14 vb4 vss ${nmos} ${width}
${prefix}17 n14 vb4 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vss n9 vout1 vss ${nmos} ${width}
${prefix}21 n9 n11 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n11 vss vss ${nmos} ${width}
${prefix}23 vdd n9 vout1 vdd ${pmos} ${mir}
R24 n10 n11 10k
R25 n11 n9 10k
R26 n9 vout1 10k
.ends blk_at_1805_output
