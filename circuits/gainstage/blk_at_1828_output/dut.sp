* Adapted from Analog Circuits SKY130. analogtobi_1828, output. See docs/blocks.md.
.subckt blk_at_1828_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n8 n16 vss vss ${nmos} ${width}
${prefix}3 n15 vin1 n14 vss ${nmos} ${width}
${prefix}4 n13 vin2 n14 vss ${nmos} ${width}
${prefix}5 n14 n11 vss vss ${nmos} ${width}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n11 vss vss ${nmos} ${width}
${prefix}11 n11 n11 vss vss ${nmos} ${width}
${prefix}12 n17 n12 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n12 vss vss ${nmos} ${width}
${prefix}17 n10 n12 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb2 vdd vdd ${pmos} ${mir}
R20 n12 n10 10k
${prefix}21 vss n7 vout1 vss ${nmos} ${width}
${prefix}22 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}23 n7 n9 vss vss ${nmos} ${width}
${prefix}24 vdd n7 vout1 vdd ${pmos} ${mir}
R25 n8 n9 10k
R26 n9 n7 10k
R27 n7 vout1 10k
.ends blk_at_1828_output
