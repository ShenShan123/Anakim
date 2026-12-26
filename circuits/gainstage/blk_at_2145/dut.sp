* Adapted from Analog Circuits SKY130. analogtobi_2145, core. See docs/blocks.md.
.subckt blk_at_2145 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 n10 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n7 n11 ${pmos} ${mir}
${prefix}4 n10 vin1 n7 n11 ${pmos} ${mir}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n6 n6 vss vss ${nmos} ${width}
${prefix}9 n12 n6 vss vss ${nmos} ${width}
${prefix}10 vb1 n9 n12 vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2145
