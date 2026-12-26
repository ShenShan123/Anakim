* Adapted from Analog Circuits SKY130. analogtobi_1996, output. See docs/blocks.md.
.subckt blk_at_1996_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin2 n13 n16 ${pmos} ${mir}
${prefix}2 n14 vin1 n13 n16 ${pmos} ${mir}
${prefix}3 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n15 n18 vss ${nmos} ${width}
${prefix}5 n14 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n14 vss vss ${nmos} ${width}
${prefix}7 n17 n14 vss vss ${nmos} ${width}
${prefix}8 n11 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n19 n12 vss vss ${nmos} ${width}
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n19 vdd vdd ${pmos} ${mir}
${prefix}13 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n12 vss vss ${nmos} ${width}
${prefix}15 n10 n12 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n12 vb2 vdd vdd ${pmos} ${mir}
R18 n12 n10 10k
${prefix}19 vss n7 vout1 vss ${nmos} ${width}
${prefix}20 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n7 n9 vss vss ${nmos} ${width}
${prefix}22 vdd n7 vout1 vdd ${pmos} ${mir}
R23 n8 n9 10k
R24 n9 n7 10k
R25 n7 vout1 10k
.ends blk_at_1996_output
