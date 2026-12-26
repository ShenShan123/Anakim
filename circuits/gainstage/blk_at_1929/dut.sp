* Adapted from Analog Circuits SKY130. analogtobi_1929, core. See docs/blocks.md.
.subckt blk_at_1929 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}2 n7 vin2 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vss vss ${nmos} ${width}
${prefix}8 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 vb2 vb1 vss ${nmos} ${width}
${prefix}11 vb2 vb1 vss vss ${nmos} ${width}
${prefix}12 vb1 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_1929
