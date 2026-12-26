* Adapted from Analog Circuits SKY130. analogtobi_2059, core. See docs/blocks.md.
.subckt blk_at_2059 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n8 vin1 n12 vss ${nmos} ${width}
${prefix}3 n9 vin2 n12 vss ${nmos} ${width}
${prefix}4 n12 n10 vss vss ${nmos} ${width}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 vb1 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}13 n11 vb2 vss vss ${nmos} ${width}
${prefix}14 n7 vb2 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n11 vdd vdd ${pmos} ${mir}
R17 vb2 n7 10k
.ends blk_at_2059
