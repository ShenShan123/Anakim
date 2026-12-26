* Adapted from Analog Circuits SKY130. analogtobi_1013, core. See docs/blocks.md.
.subckt blk_at_1013 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 n12 vdd ${pmos} ${mir}
${prefix}2 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}4 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n6 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vss vss ${nmos} ${width}
${prefix}9 n11 n13 vss vss ${nmos} ${width}
${prefix}10 vout1 n9 n11 vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vss vss ${nmos} ${width}
${prefix}13 n7 vb1 vss vss ${nmos} ${width}
${prefix}14 n8 vin1 n7 vss ${nmos} ${width}
${prefix}15 n6 vin2 n7 vss ${nmos} ${width}
C16 vout1 vss 1p
.ends blk_at_1013
