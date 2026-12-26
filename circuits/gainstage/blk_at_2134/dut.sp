* Adapted from Analog Circuits SKY130. analogtobi_2134, core. See docs/blocks.md.
.subckt blk_at_2134 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n8 n12 ${pmos} ${mir}
${prefix}4 n11 vin1 n8 n12 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n14 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vss vss ${nmos} ${width}
${prefix}13 n13 n7 vss vss ${nmos} ${width}
${prefix}14 vb2 n10 n13 vss ${nmos} ${width}
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 n7 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n10 vb2 vdd vdd ${pmos} ${mir}
.ends blk_at_2134
