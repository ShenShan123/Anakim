* Adapted from Analog Circuits SKY130. analogtobi_2127, core. See docs/blocks.md.
.subckt blk_at_2127 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n9 n9 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n6 n10 ${pmos} ${mir}
${prefix}4 n9 vin1 n6 n10 ${pmos} ${mir}
${prefix}5 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n12 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
R12 vdd n8 10k
${prefix}13 n11 n8 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_2127
