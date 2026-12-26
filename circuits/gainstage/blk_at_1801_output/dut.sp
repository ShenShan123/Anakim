* Adapted from Analog Circuits SKY130. analogtobi_1801, output. See docs/blocks.md.
.subckt blk_at_1801_output vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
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
${prefix}15 n13 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n13 vdd vdd ${pmos} ${mir}
${prefix}19 vss n9 vout1 vss ${nmos} ${width}
${prefix}20 n9 n11 vdd vdd ${pmos} ${mir}
${prefix}21 n9 n11 vss vss ${nmos} ${width}
${prefix}22 vdd n9 vout1 vdd ${pmos} ${mir}
R23 n10 n11 10k
R24 n11 n9 10k
R25 n9 vout1 10k
.ends blk_at_1801_output
