* Adapted from Analog Circuits SKY130. analogtobi_1859, output. See docs/blocks.md.
.subckt blk_at_1859_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n16 vin2 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vin1 n12 n15 ${pmos} ${mir}
${prefix}5 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n16 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n10 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n17 n11 vss vss ${nmos} ${width}
${prefix}13 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}16 n11 n11 vss vss ${nmos} ${width}
${prefix}17 n9 n11 vss vss ${nmos} ${width}
${prefix}18 n11 n9 vdd vdd ${pmos} ${mir}
R19 vdd n11 10k
R20 vdd n9 10k
${prefix}21 vss n6 vout1 vss ${nmos} ${width}
${prefix}22 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}23 n6 n8 vss vss ${nmos} ${width}
${prefix}24 vdd n6 vout1 vdd ${pmos} ${mir}
R25 n7 n8 10k
R26 n8 n6 10k
R27 n6 vout1 10k
.ends blk_at_1859_output
