* Adapted from Analog Circuits SKY130. analogtobi_1781, output. See docs/blocks.md.
.subckt blk_at_1781_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n13 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 n17 vss ${nmos} ${width}
${prefix}10 n8 n11 n16 vss ${nmos} ${width}
${prefix}11 n15 vin1 n14 vss ${nmos} ${width}
${prefix}12 n13 vin2 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n10 vss vss ${nmos} ${width}
${prefix}15 n16 n10 vss vss ${nmos} ${width}
${prefix}16 n22 n11 vss vss ${nmos} ${width}
${prefix}17 n11 n11 n22 vss ${nmos} ${width}
${prefix}18 n11 n12 vdd vdd ${pmos} ${mir}
R19 n12 vss 10k
${prefix}20 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}21 vss n7 vout1 vss ${nmos} ${width}
${prefix}22 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}23 n7 n9 vss vss ${nmos} ${width}
${prefix}24 vdd n7 vout1 vdd ${pmos} ${mir}
R25 n8 n9 10k
R26 n9 n7 10k
R27 n7 vout1 10k
.ends blk_at_1781_output
