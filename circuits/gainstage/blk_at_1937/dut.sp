* Adapted from Analog Circuits SKY130. analogtobi_1937, core. See docs/blocks.md.
.subckt blk_at_1937 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}2 n7 vin2 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n7 n12 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vss vss ${nmos} ${width}
${prefix}9 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n10 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_1937
