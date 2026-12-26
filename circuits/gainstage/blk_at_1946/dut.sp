* Adapted from Analog Circuits SKY130. analogtobi_1946, core. See docs/blocks.md.
.subckt blk_at_1946 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n9 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 vb2 vb1 vss ${nmos} ${width}
${prefix}11 vb2 vb1 vss vss ${nmos} ${width}
${prefix}12 vb1 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n11 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1946
