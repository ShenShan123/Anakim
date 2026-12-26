* Adapted from Analog Circuits SKY130. analogtobi_1831, output. See docs/blocks.md.
.subckt blk_at_1831_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n8 n16 vss vss ${nmos} ${width}
${prefix}3 n15 vin1 n14 vss ${nmos} ${width}
${prefix}4 n12 vin2 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n17 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb2 vdd vdd ${pmos} ${mir}
R18 n13 vss 10k
${prefix}19 n11 n11 vss vss ${nmos} ${width}
${prefix}20 vb2 n11 n13 vss ${nmos} ${width}
${prefix}21 vss n7 vout1 vss ${nmos} ${width}
${prefix}22 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}23 n7 n9 vss vss ${nmos} ${width}
${prefix}24 vdd n7 vout1 vdd ${pmos} ${mir}
R25 n8 n9 10k
R26 n9 n7 10k
R27 n7 vout1 10k
.ends blk_at_1831_output
