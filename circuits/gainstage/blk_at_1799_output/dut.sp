* Adapted from Analog Circuits SKY130. analogtobi_1799, output. See docs/blocks.md.
.subckt blk_at_1799_output vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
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
R15 vb3 vss 10k
${prefix}16 n13 n14 vb3 vss ${nmos} ${width}
${prefix}17 n14 vb3 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vss n8 vout1 vss ${nmos} ${width}
${prefix}21 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n10 vss vss ${nmos} ${width}
${prefix}23 vdd n8 vout1 vdd ${pmos} ${mir}
R24 n9 n10 10k
R25 n10 n8 10k
R26 n8 vout1 10k
.ends blk_at_1799_output
