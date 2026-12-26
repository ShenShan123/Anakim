* Adapted from Analog Circuits SKY130. analogtobi_1782, core. See docs/blocks.md.
.subckt blk_at_1782 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n9 vdd ${pmos} ${mir}
${prefix}4 n7 vb1 n8 vdd ${pmos} ${mir}
${prefix}5 n12 vin2 n13 n16 ${pmos} ${mir}
${prefix}6 n14 vin1 n13 n16 ${pmos} ${mir}
${prefix}7 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n12 vss vss ${nmos} ${width}
${prefix}9 n18 n14 vss vss ${nmos} ${width}
${prefix}10 n19 n12 vss vss ${nmos} ${width}
${prefix}11 n15 n14 vss vss ${nmos} ${width}
${prefix}12 vout1 n10 n17 vss ${nmos} ${width}
${prefix}13 n7 n10 n18 vss ${nmos} ${width}
${prefix}14 n12 n10 n19 vss ${nmos} ${width}
${prefix}15 n14 n10 n15 vss ${nmos} ${width}
${prefix}16 n20 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n20 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
R19 n11 vss 10k
${prefix}20 n11 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_1782
