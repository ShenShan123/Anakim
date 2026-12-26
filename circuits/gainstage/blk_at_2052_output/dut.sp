* Adapted from Analog Circuits SKY130. analogtobi_2052, output. See docs/blocks.md.
.subckt blk_at_2052_output vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n8 n13 vss vss ${nmos} ${width}
${prefix}2 n11 vin1 n15 vss ${nmos} ${width}
${prefix}3 n12 vin2 n15 vss ${nmos} ${width}
${prefix}4 n15 n13 vss vss ${nmos} ${width}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n11 vdd vdd ${pmos} ${mir}
C8 n8 n11 1p
${prefix}9 vb1 n13 vss vss ${nmos} ${width}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 n16 n14 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}14 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n14 vss vss ${nmos} ${width}
${prefix}16 n10 n14 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n14 vb2 vdd vdd ${pmos} ${mir}
R19 n14 n10 10k
${prefix}20 vss n7 vout1 vss ${nmos} ${width}
${prefix}21 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}22 n7 n9 vss vss ${nmos} ${width}
${prefix}23 vdd n7 vout1 vdd ${pmos} ${mir}
R24 n8 n9 10k
R25 n9 n7 10k
R26 n7 vout1 10k
.ends blk_at_2052_output
