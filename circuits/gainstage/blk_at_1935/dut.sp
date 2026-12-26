* Adapted from Analog Circuits SKY130. analogtobi_1935, core. See docs/blocks.md.
.subckt blk_at_1935 vb1 vdd vin1 vin2 vout1 vss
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
${prefix}12 n6 n6 vss vss ${nmos} ${width}
${prefix}13 n10 n6 vss vss ${nmos} ${width}
${prefix}14 n9 vb1 n10 vss ${nmos} ${width}
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n6 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}18 vb1 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_1935
