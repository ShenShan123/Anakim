* Adapted from Analog Circuits SKY130. analogtobi_2159, core. See docs/blocks.md.
.subckt blk_at_2159 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n8 n12 ${pmos} ${mir}
${prefix}4 n11 vin1 n8 n12 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n9 n14 vss vss ${nmos} ${width}
${prefix}8 n14 n14 vss vss ${nmos} ${width}
${prefix}9 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vss vss ${nmos} ${width}
${prefix}13 n13 n7 vss vss ${nmos} ${width}
${prefix}14 n10 vb2 n13 vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}17 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n10 vdd vdd ${pmos} ${mir}
.ends blk_at_2159
