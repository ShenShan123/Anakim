* Adapted from Analog Circuits SKY130. analogtobi_2178, core. See docs/blocks.md.
.subckt blk_at_2178 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}2 n12 vin2 n11 vss ${nmos} ${width}
${prefix}3 n11 vb1 vss vss ${nmos} ${width}
${prefix}4 n12 n9 n8 vdd ${pmos} ${mir}
${prefix}5 vout1 n9 n7 vdd ${pmos} ${mir}
${prefix}6 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n10 vss vss ${nmos} ${width}
${prefix}9 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 n13 vdd ${pmos} ${mir}
${prefix}11 vb2 n10 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vss vss ${nmos} ${width}
${prefix}13 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb2 vdd vdd ${pmos} ${mir}
.ends blk_at_2178
