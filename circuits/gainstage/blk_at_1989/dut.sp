* Adapted from Analog Circuits SKY130. analogtobi_1989, core. See docs/blocks.md.
.subckt blk_at_1989 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n13 ${pmos} ${mir}
${prefix}2 n10 vin1 n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n10 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n10 vss vss ${nmos} ${width}
${prefix}7 n14 n10 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n7 n8 vss vss ${nmos} ${width}
${prefix}10 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}13 n8 vb2 vdd vdd ${pmos} ${mir}
R14 n11 vss 10k
${prefix}15 n8 n8 vss vss ${nmos} ${width}
${prefix}16 vb2 n8 n11 vss ${nmos} ${width}
.ends blk_at_1989
