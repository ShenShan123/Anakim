* Adapted from Analog Circuits SKY130. analogtobi_1973, output. See docs/blocks.md.
.subckt blk_at_1973_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin1 n14 vss ${nmos} ${width}
${prefix}2 n13 vin2 n14 vss ${nmos} ${width}
${prefix}3 n14 n11 vss vss ${nmos} ${width}
${prefix}4 n13 n16 n17 vdd ${pmos} ${mir}
${prefix}5 n8 n16 n18 vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 vss vss ${nmos} ${width}
${prefix}13 n15 n10 vss vss ${nmos} ${width}
${prefix}14 n12 vb2 n15 vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n12 vdd vdd ${pmos} ${mir}
${prefix}19 vss n7 vout1 vss ${nmos} ${width}
${prefix}20 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n7 n9 vss vss ${nmos} ${width}
${prefix}22 vdd n7 vout1 vdd ${pmos} ${mir}
R23 n8 n9 10k
R24 n9 n7 10k
R25 n7 vout1 10k
.ends blk_at_1973_output
