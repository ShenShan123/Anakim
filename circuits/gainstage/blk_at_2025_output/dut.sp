* Adapted from Analog Circuits SKY130. analogtobi_2025, output. See docs/blocks.md.
.subckt blk_at_2025_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin2 n12 n15 ${pmos} ${mir}
${prefix}2 n13 vin1 n12 n15 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n10 n18 vss vss ${nmos} ${width}
${prefix}10 n18 n18 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n11 vdd vdd ${pmos} ${mir}
${prefix}14 n11 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vss n7 vout1 vss ${nmos} ${width}
${prefix}19 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}20 n7 n9 vss vss ${nmos} ${width}
${prefix}21 vdd n7 vout1 vdd ${pmos} ${mir}
R22 n8 n9 10k
R23 n9 n7 10k
R24 n7 vout1 10k
.ends blk_at_2025_output
