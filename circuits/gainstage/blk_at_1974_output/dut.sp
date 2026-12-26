* Adapted from Analog Circuits SKY130. analogtobi_1974, output. See docs/blocks.md.
.subckt blk_at_1974_output vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n9 vin1 n14 vss ${nmos} ${width}
${prefix}2 n13 vin2 n14 vss ${nmos} ${width}
${prefix}3 n14 n11 vss vss ${nmos} ${width}
${prefix}4 n13 n16 n17 vdd ${pmos} ${mir}
${prefix}5 n9 n16 n18 vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vb3 vb2 vss ${nmos} ${width}
${prefix}13 vb3 vb2 vss vss ${nmos} ${width}
${prefix}14 vb2 n15 vss vss ${nmos} ${width}
${prefix}15 n15 n15 vss vss ${nmos} ${width}
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}17 vb3 n12 vdd vdd ${pmos} ${mir}
${prefix}18 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}19 vss n8 vout1 vss ${nmos} ${width}
${prefix}20 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}21 n8 n10 vss vss ${nmos} ${width}
${prefix}22 vdd n8 vout1 vdd ${pmos} ${mir}
R23 n9 n10 10k
R24 n10 n8 10k
R25 n8 vout1 10k
.ends blk_at_1974_output
