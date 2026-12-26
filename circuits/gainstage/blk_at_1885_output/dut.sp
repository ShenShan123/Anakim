* Adapted from Analog Circuits SKY130. analogtobi_1885, output. See docs/blocks.md.
.subckt blk_at_1885_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n17 vin2 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vin1 n12 n15 ${pmos} ${mir}
${prefix}5 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n17 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n10 n16 vss vss ${nmos} ${width}
${prefix}12 n16 n16 vss vss ${nmos} ${width}
${prefix}13 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n11 vb2 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vss n7 vout1 vss ${nmos} ${width}
${prefix}21 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n9 vss vss ${nmos} ${width}
${prefix}23 vdd n7 vout1 vdd ${pmos} ${mir}
R24 n8 n9 10k
R25 n9 n7 10k
R26 n7 vout1 10k
.ends blk_at_1885_output
