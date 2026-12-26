* Adapted from Analog Circuits SKY130. analogtobi_1811, core. See docs/blocks.md.
.subckt blk_at_1811 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n12 n12 vss vss ${nmos} ${width}
${prefix}2 vout1 n12 vss vss ${nmos} ${width}
${prefix}3 n11 vin1 n10 vss ${nmos} ${width}
${prefix}4 n8 vin2 n10 vss ${nmos} ${width}
${prefix}5 n10 n6 vss vss ${nmos} ${width}
${prefix}6 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n7 n9 vb1 vss ${nmos} ${width}
${prefix}14 n9 vb1 vss vss ${nmos} ${width}
${prefix}15 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n7 vdd vdd ${pmos} ${mir}
.ends blk_at_1811
