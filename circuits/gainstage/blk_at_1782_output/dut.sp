* Adapted from Analog Circuits SKY130. analogtobi_1782, output. See docs/blocks.md.
.subckt blk_at_1782_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 vin2 n16 n19 ${pmos} ${mir}
${prefix}6 n17 vin1 n16 n19 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n15 vss vss ${nmos} ${width}
${prefix}9 n21 n17 vss vss ${nmos} ${width}
${prefix}10 n22 n15 vss vss ${nmos} ${width}
${prefix}11 n18 n17 vss vss ${nmos} ${width}
${prefix}12 n8 n13 n20 vss ${nmos} ${width}
${prefix}13 n10 n13 n21 vss ${nmos} ${width}
${prefix}14 n15 n13 n22 vss ${nmos} ${width}
${prefix}15 n17 n13 n18 vss ${nmos} ${width}
${prefix}16 n23 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n23 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
R19 n14 vss 10k
${prefix}20 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}21 vss n7 vout1 vss ${nmos} ${width}
${prefix}22 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}23 n7 n9 vss vss ${nmos} ${width}
${prefix}24 vdd n7 vout1 vdd ${pmos} ${mir}
R25 n8 n9 10k
R26 n9 n7 10k
R27 n7 vout1 10k
.ends blk_at_1782_output
