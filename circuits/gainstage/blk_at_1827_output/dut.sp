* Adapted from Analog Circuits SKY130. analogtobi_1827, output. See docs/blocks.md.
.subckt blk_at_1827_output vb1 vb2 vdd vin1 vin2 vout1 vss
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
${prefix}12 n16 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 vss n7 vout1 vss ${nmos} ${width}
${prefix}21 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n9 vss vss ${nmos} ${width}
${prefix}23 vdd n7 vout1 vdd ${pmos} ${mir}
R24 n8 n9 10k
R25 n9 n7 10k
R26 n7 vout1 10k
.ends blk_at_1827_output
