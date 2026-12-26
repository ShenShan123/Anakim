* Adapted from Analog Circuits SKY130. analogtobi_2159, output. See docs/blocks.md.
.subckt blk_at_2159_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n14 vss vss ${nmos} ${width}
${prefix}3 n8 vin2 n11 n15 ${pmos} ${mir}
${prefix}4 n14 vin1 n11 n15 ${pmos} ${mir}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n12 n17 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 vss vss ${nmos} ${width}
${prefix}13 n16 n10 vss vss ${nmos} ${width}
${prefix}14 n13 vb2 n16 vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}19 vss n7 vout1 vss ${nmos} ${width}
${prefix}20 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}21 n7 n9 vss vss ${nmos} ${width}
${prefix}22 vdd n7 vout1 vdd ${pmos} ${mir}
R23 n8 n9 10k
R24 n9 n7 10k
R25 n7 vout1 10k
.ends blk_at_2159_output
