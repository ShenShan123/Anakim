* Adapted from Analog Circuits SKY130. analogtobi_1863, output. See docs/blocks.md.
.subckt blk_at_1863_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n17 vin2 n13 n16 ${pmos} ${mir}
${prefix}4 n14 vin1 n13 n16 ${pmos} ${mir}
${prefix}5 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n17 vss vss ${nmos} ${width}
${prefix}7 n15 n14 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n14 n14 vss vss ${nmos} ${width}
${prefix}10 n10 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n18 n11 vss vss ${nmos} ${width}
${prefix}13 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
R16 n11 vss 10k
${prefix}17 vb2 n12 n11 vss ${nmos} ${width}
${prefix}18 n12 n11 vss vss ${nmos} ${width}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vss n7 vout1 vss ${nmos} ${width}
${prefix}22 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}23 n7 n9 vss vss ${nmos} ${width}
${prefix}24 vdd n7 vout1 vdd ${pmos} ${mir}
R25 n8 n9 10k
R26 n9 n7 10k
R27 n7 vout1 10k
.ends blk_at_1863_output
