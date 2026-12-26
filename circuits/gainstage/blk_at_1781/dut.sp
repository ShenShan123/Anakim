* Adapted from Analog Circuits SKY130. analogtobi_1781, core. See docs/blocks.md.
.subckt blk_at_1781 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n10 vb1 n18 vdd ${pmos} ${mir}
${prefix}2 n12 vb1 n17 vdd ${pmos} ${mir}
${prefix}3 n7 vb1 n16 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}5 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 n14 vss ${nmos} ${width}
${prefix}10 vout1 n8 n13 vss ${nmos} ${width}
${prefix}11 n12 vin1 n11 vss ${nmos} ${width}
${prefix}12 n10 vin2 n11 vss ${nmos} ${width}
${prefix}13 n11 vb2 vss vss ${nmos} ${width}
${prefix}14 n14 n7 vss vss ${nmos} ${width}
${prefix}15 n13 n7 vss vss ${nmos} ${width}
${prefix}16 n19 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n8 n19 vss ${nmos} ${width}
${prefix}18 n8 n9 vdd vdd ${pmos} ${mir}
R19 n9 vss 10k
${prefix}20 n9 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_1781
