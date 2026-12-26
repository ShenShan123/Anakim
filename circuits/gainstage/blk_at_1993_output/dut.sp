* Adapted from Analog Circuits SKY130. analogtobi_1993, output. See docs/blocks.md.
.subckt blk_at_1993_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin2 n11 n14 ${pmos} ${mir}
${prefix}2 n12 vin1 n11 n14 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 n7 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n9 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n18 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n18 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n18 vdd vdd ${pmos} ${mir}
R14 vdd n10 10k
${prefix}15 n17 n10 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vss vss ${nmos} ${width}
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}19 vss n6 vout1 vss ${nmos} ${width}
${prefix}20 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}21 n6 n8 vss vss ${nmos} ${width}
${prefix}22 vdd n6 vout1 vdd ${pmos} ${mir}
R23 n7 n8 10k
R24 n8 n6 10k
R25 n6 vout1 10k
.ends blk_at_1993_output
