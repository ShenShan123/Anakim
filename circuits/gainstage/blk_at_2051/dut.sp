* Adapted from Analog Circuits SKY130. analogtobi_2051, core. See docs/blocks.md.
.subckt blk_at_2051 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n7 vin1 n11 vss ${nmos} ${width}
${prefix}3 n8 vin2 n11 vss ${nmos} ${width}
${prefix}4 n11 n9 vss vss ${nmos} ${width}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 vb1 n9 vss vss ${nmos} ${width}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n12 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n10 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n10 vb2 vdd vdd ${pmos} ${mir}
.ends blk_at_2051
