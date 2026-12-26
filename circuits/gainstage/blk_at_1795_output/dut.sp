* Adapted from Analog Circuits SKY130. analogtobi_1795, output. See docs/blocks.md.
.subckt blk_at_1795_output vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n19 vin2 n14 n16 ${pmos} ${mir}
${prefix}2 n20 vin1 n14 n16 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb2 n18 vdd ${pmos} ${mir}
${prefix}5 n9 vb2 n17 vdd ${pmos} ${mir}
${prefix}6 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n11 vss vss ${nmos} ${width}
${prefix}9 n19 n11 vss vss ${nmos} ${width}
${prefix}10 n15 n12 n20 vss ${nmos} ${width}
${prefix}11 n9 n12 n19 vss ${nmos} ${width}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb3 vss vss ${nmos} ${width}
${prefix}16 vb3 vb3 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}19 vss n8 vout1 vss ${nmos} ${width}
${prefix}20 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n8 n10 vss vss ${nmos} ${width}
${prefix}22 vdd n8 vout1 vdd ${pmos} ${mir}
R23 n9 n10 10k
R24 n10 n8 10k
R25 n8 vout1 10k
.ends blk_at_1795_output
