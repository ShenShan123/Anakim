* Adapted from Analog Circuits SKY130. analogtobi_2082, output. See docs/blocks.md.
.subckt blk_at_2082_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n12 vss vss ${nmos} ${width}
${prefix}4 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n13 vin2 n11 n14 ${pmos} ${mir}
${prefix}7 n12 vin1 n11 n14 ${pmos} ${mir}
C8 n7 n13 1p
${prefix}9 n9 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n16 n10 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n16 vdd vdd ${pmos} ${mir}
${prefix}14 n16 n16 vdd vdd ${pmos} ${mir}
R15 vdd n10 10k
${prefix}16 n15 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}20 vss n6 vout1 vss ${nmos} ${width}
${prefix}21 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}22 n6 n8 vss vss ${nmos} ${width}
${prefix}23 vdd n6 vout1 vdd ${pmos} ${mir}
R24 n7 n8 10k
R25 n8 n6 10k
R26 n6 vout1 10k
.ends blk_at_2082_output
