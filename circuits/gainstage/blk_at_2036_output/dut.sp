* Adapted from Analog Circuits SKY130. analogtobi_2036, output. See docs/blocks.md.
.subckt blk_at_2036_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n15 vss vss ${nmos} ${width}
${prefix}2 n10 vin1 n17 vss ${nmos} ${width}
${prefix}3 n14 vin2 n17 vss ${nmos} ${width}
${prefix}4 n17 n15 vss vss ${nmos} ${width}
${prefix}5 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n10 vdd vdd ${pmos} ${mir}
C8 n7 n10 1p
${prefix}9 n15 n15 vss vss ${nmos} ${width}
${prefix}10 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 vb1 vss ${nmos} ${width}
${prefix}12 n13 n9 n11 vss ${nmos} ${width}
${prefix}13 n12 n12 n11 vss ${nmos} ${width}
${prefix}14 n9 n9 n13 vss ${nmos} ${width}
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n16 n13 vss vss ${nmos} ${width}
${prefix}17 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}18 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}19 vb1 n16 vdd vdd ${pmos} ${mir}
${prefix}20 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}21 vss n6 vout1 vss ${nmos} ${width}
${prefix}22 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}23 n6 n8 vss vss ${nmos} ${width}
${prefix}24 vdd n6 vout1 vdd ${pmos} ${mir}
R25 n7 n8 10k
R26 n8 n6 10k
R27 n6 vout1 10k
.ends blk_at_2036_output
