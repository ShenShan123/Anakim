* Adapted from Analog Circuits SKY130. analogtobi_1834, output. See docs/blocks.md.
.subckt blk_at_1834_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 n8 n15 vss vss ${nmos} ${width}
${prefix}3 n14 vin1 n13 vss ${nmos} ${width}
${prefix}4 n12 vin2 n13 vss ${nmos} ${width}
${prefix}5 n13 n10 vss vss ${nmos} ${width}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n11 vdd vdd ${pmos} ${mir}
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
.ends blk_at_1834_output
