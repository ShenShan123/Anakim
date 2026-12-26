* Adapted from Analog Circuits SKY130. analogtobi_2144, output. See docs/blocks.md.
.subckt blk_at_2144_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n16 vss vss ${nmos} ${width}
${prefix}2 n16 n16 vss vss ${nmos} ${width}
${prefix}3 n7 vin2 n13 n17 ${pmos} ${mir}
${prefix}4 n16 vin1 n13 n17 ${pmos} ${mir}
${prefix}5 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n15 vss vss ${nmos} ${width}
${prefix}7 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n11 n15 vss ${nmos} ${width}
${prefix}9 n12 n9 n10 vss ${nmos} ${width}
${prefix}10 n11 n11 n10 vss ${nmos} ${width}
${prefix}11 n9 n9 n12 vss ${nmos} ${width}
${prefix}12 n15 n15 vss vss ${nmos} ${width}
${prefix}13 vb1 n12 vss vss ${nmos} ${width}
${prefix}14 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 vss n6 vout1 vss ${nmos} ${width}
${prefix}19 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}20 n6 n8 vss vss ${nmos} ${width}
${prefix}21 vdd n6 vout1 vdd ${pmos} ${mir}
R22 n7 n8 10k
R23 n8 n6 10k
R24 n6 vout1 10k
.ends blk_at_2144_output
