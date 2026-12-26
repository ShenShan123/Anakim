* Adapted from Analog Circuits SKY130. analogtobi_1996, core. See docs/blocks.md.
.subckt blk_at_1996 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n10 n13 ${pmos} ${mir}
${prefix}2 n11 vin1 n10 n13 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n16 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n16 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n9 vss vss ${nmos} ${width}
${prefix}15 n7 n9 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n9 vb2 vdd vdd ${pmos} ${mir}
R18 n9 n7 10k
.ends blk_at_1996
