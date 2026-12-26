* Adapted from Analog Circuits SKY130. analogtobi_1930, core. See docs/blocks.md.
.subckt blk_at_1930 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}2 n6 vin2 n9 vss ${nmos} ${width}
${prefix}3 n9 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n6 n10 vss vss ${nmos} ${width}
${prefix}8 n10 n10 vss vss ${nmos} ${width}
${prefix}9 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1930
