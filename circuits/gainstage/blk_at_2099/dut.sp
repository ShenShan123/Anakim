* Adapted from Analog Circuits SKY130. analogtobi_2099, core. See docs/blocks.md.
.subckt blk_at_2099 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vin2 n10 n13 ${pmos} ${mir}
${prefix}7 n11 vin1 n10 n13 ${pmos} ${mir}
C8 vout1 n12 1p
${prefix}9 n7 n8 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n6 n6 vss vss ${nmos} ${width}
${prefix}12 n9 n6 vss vss ${nmos} ${width}
${prefix}13 vb1 n8 n9 vss ${nmos} ${width}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 n8 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2099
