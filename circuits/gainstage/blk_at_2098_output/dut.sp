* Adapted from Analog Circuits SKY130. analogtobi_2098, output. See docs/blocks.md.
.subckt blk_at_2098_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n17 vss vss ${nmos} ${width}
${prefix}2 n17 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n16 vss vss ${nmos} ${width}
${prefix}4 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n17 vin2 n15 n18 ${pmos} ${mir}
${prefix}7 n16 vin1 n15 n18 ${pmos} ${mir}
C8 n7 n17 1p
${prefix}9 n13 n14 vss vss ${nmos} ${width}
${prefix}10 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n11 n14 vss ${nmos} ${width}
${prefix}12 n12 n9 n10 vss ${nmos} ${width}
${prefix}13 n11 n11 n10 vss ${nmos} ${width}
${prefix}14 n9 n9 n12 vss ${nmos} ${width}
${prefix}15 n14 n14 vss vss ${nmos} ${width}
${prefix}16 vb1 n12 vss vss ${nmos} ${width}
${prefix}17 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}21 vss n6 vout1 vss ${nmos} ${width}
${prefix}22 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}23 n6 n8 vss vss ${nmos} ${width}
${prefix}24 vdd n6 vout1 vdd ${pmos} ${mir}
R25 n7 n8 10k
R26 n8 n6 10k
R27 n6 vout1 10k
.ends blk_at_2098_output
