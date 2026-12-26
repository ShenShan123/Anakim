* Adapted from Analog Circuits SKY130. analogtobi_2144, core. See docs/blocks.md.
.subckt blk_at_2144 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n10 n14 ${pmos} ${mir}
${prefix}4 n13 vin1 n10 n14 ${pmos} ${mir}
${prefix}5 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n12 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n8 n12 vss ${nmos} ${width}
${prefix}9 n9 n6 n7 vss ${nmos} ${width}
${prefix}10 n8 n8 n7 vss ${nmos} ${width}
${prefix}11 n6 n6 n9 vss ${nmos} ${width}
${prefix}12 n12 n12 vss vss ${nmos} ${width}
${prefix}13 vb1 n9 vss vss ${nmos} ${width}
${prefix}14 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2144
