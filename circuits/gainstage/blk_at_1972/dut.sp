* Adapted from Analog Circuits SKY130. analogtobi_1972, core. See docs/blocks.md.
.subckt blk_at_1972 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n9 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n7 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 n8 vdd vdd ${pmos} ${mir}
R14 n11 vss 10k
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n8 vb2 n11 vss ${nmos} ${width}
.ends blk_at_1972
