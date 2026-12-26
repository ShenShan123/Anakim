* Adapted from Analog Circuits SKY130. analogtobi_1953, core. See docs/blocks.md.
.subckt blk_at_1953 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n9 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 vb1 n8 vss vss ${nmos} ${width}
${prefix}10 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}13 n8 vb2 vdd vdd ${pmos} ${mir}
R14 n11 vss 10k
${prefix}15 n8 n8 vss vss ${nmos} ${width}
${prefix}16 vb2 n8 n11 vss ${nmos} ${width}
.ends blk_at_1953
