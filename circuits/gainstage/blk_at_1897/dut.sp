* Adapted from Analog Circuits SKY130. analogtobi_1897, core. See docs/blocks.md.
.subckt blk_at_1897 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n13 vss ${nmos} ${width}
${prefix}2 vb1 vin2 n13 vss ${nmos} ${width}
${prefix}3 n13 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n9 vb2 vss ${nmos} ${width}
${prefix}9 n10 n7 n8 vss ${nmos} ${width}
${prefix}10 n9 n9 n8 vss ${nmos} ${width}
${prefix}11 n7 n7 n10 vss ${nmos} ${width}
${prefix}12 vb2 vb2 vss vss ${nmos} ${width}
${prefix}13 n12 n10 vss vss ${nmos} ${width}
${prefix}14 n9 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
.ends blk_at_1897
