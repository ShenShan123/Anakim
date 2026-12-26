* Adapted from Analog Circuits SKY130. analogtobi_1834, core. See docs/blocks.md.
.subckt blk_at_1834 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n12 n12 vss vss ${nmos} ${width}
${prefix}2 vout1 n12 vss vss ${nmos} ${width}
${prefix}3 n11 vin1 n10 vss ${nmos} ${width}
${prefix}4 n9 vin2 n10 vss ${nmos} ${width}
${prefix}5 n10 n7 vss vss ${nmos} ${width}
${prefix}6 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1834
