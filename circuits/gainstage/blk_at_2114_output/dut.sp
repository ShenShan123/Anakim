* Adapted from Analog Circuits SKY130. analogtobi_2114, output. See docs/blocks.md.
.subckt blk_at_2114_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n15 vin2 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vin1 n13 n16 ${pmos} ${mir}
C8 n8 n15 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n11 n17 vss vss ${nmos} ${width}
${prefix}11 n17 n17 vss vss ${nmos} ${width}
${prefix}12 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}14 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 vb2 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n12 vdd vdd ${pmos} ${mir}
R19 vb2 n10 10k
${prefix}20 vss n7 vout1 vss ${nmos} ${width}
${prefix}21 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n9 vss vss ${nmos} ${width}
${prefix}23 vdd n7 vout1 vdd ${pmos} ${mir}
R24 n8 n9 10k
R25 n9 n7 10k
R26 n7 vout1 10k
.ends blk_at_2114_output
