* Adapted from Analog Circuits SKY130. analogtobi_0628, output. See docs/blocks.md.
.subckt blk_at_0628_output ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n12 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 n12 n11 vss vss ${nmos} ${width}
${prefix}4 n13 vin1 n10 vss ${nmos} ${width}
${prefix}5 ib1 vin2 n10 vss ${nmos} ${width}
${prefix}6 n15 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n9 n16 vss ${nmos} ${width}
${prefix}8 n10 n9 n15 vss ${nmos} ${width}
${prefix}9 n16 n9 vss vss ${nmos} ${width}
${prefix}10 n7 ib1 vdd vdd ${pmos} ${mir}
${prefix}11 n12 ib1 n13 vdd ${pmos} ${mir}
${prefix}12 n11 ib1 n14 vdd ${pmos} ${mir}
${prefix}13 n13 ib1 vdd vdd ${pmos} ${mir}
${prefix}14 n14 ib1 vdd vdd ${pmos} ${mir}
${prefix}15 n9 ib1 n17 vdd ${pmos} ${mir}
${prefix}16 ib1 ib1 n18 vdd ${pmos} ${mir}
${prefix}17 n17 ib1 vdd vdd ${pmos} ${mir}
${prefix}18 n18 ib1 vdd vdd ${pmos} ${mir}
C19 n7 n12 1p
${prefix}20 vss n6 vout1 vss ${nmos} ${width}
${prefix}21 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}22 n6 n8 vss vss ${nmos} ${width}
${prefix}23 vdd n6 vout1 vdd ${pmos} ${mir}
R24 n7 n8 10k
R25 n8 n6 10k
R26 n6 vout1 10k
.ends blk_at_0628_output
