* Adapted from Analog Circuits SKY130. analogtobi_2079, output. See docs/blocks.md.
.subckt blk_at_2079_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n16 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n15 vss vss ${nmos} ${width}
${prefix}4 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n16 vin2 n14 n17 ${pmos} ${mir}
${prefix}7 n15 vin1 n14 n17 ${pmos} ${mir}
C8 n8 n16 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n11 n12 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n13 n10 vss vss ${nmos} ${width}
${prefix}15 vb2 n12 n13 vss ${nmos} ${width}
${prefix}16 n12 n12 vss vss ${nmos} ${width}
${prefix}17 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 vss n7 vout1 vss ${nmos} ${width}
${prefix}21 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n9 vss vss ${nmos} ${width}
${prefix}23 vdd n7 vout1 vdd ${pmos} ${mir}
R24 n8 n9 10k
R25 n9 n7 10k
R26 n7 vout1 10k
.ends blk_at_2079_output
