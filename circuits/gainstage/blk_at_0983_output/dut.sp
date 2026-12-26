* Adapted from Analog Circuits SKY130. analogtobi_0983, output. See docs/blocks.md.
.subckt blk_at_0983_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n19 vdd vdd ${pmos} ${mir}
${prefix}2 vss n18 n19 vdd ${pmos} ${mir}
${prefix}3 n19 n13 vdd vdd ${pmos} ${mir}
${prefix}4 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n14 n12 vdd ${pmos} ${mir}
${prefix}6 n18 n14 n11 vdd ${pmos} ${mir}
${prefix}7 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n7 vb1 vss vss ${nmos} ${width}
${prefix}11 n15 vb1 vss vss ${nmos} ${width}
${prefix}12 n9 vin2 n15 vss ${nmos} ${width}
${prefix}13 n17 vin2 n15 vss ${nmos} ${width}
${prefix}14 n17 vin1 n15 vss ${nmos} ${width}
${prefix}15 n10 vin1 n15 vss ${nmos} ${width}
${prefix}16 n14 n16 n10 vss ${nmos} ${width}
${prefix}17 n16 n16 n15 vss ${nmos} ${width}
${prefix}18 n18 n16 n9 vss ${nmos} ${width}
R19 n13 n14 10k
C20 n18 n7 1p
${prefix}21 vss n6 vout1 vss ${nmos} ${width}
${prefix}22 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}23 n6 n8 vss vss ${nmos} ${width}
${prefix}24 vdd n6 vout1 vdd ${pmos} ${mir}
R25 n7 n8 10k
R26 n8 n6 10k
R27 n6 vout1 10k
.ends blk_at_0983_output
