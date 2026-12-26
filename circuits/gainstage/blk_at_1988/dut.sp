* Adapted from Analog Circuits SKY130. analogtobi_1988, core. See docs/blocks.md.
.subckt blk_at_1988 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n13 ${pmos} ${mir}
${prefix}2 n11 vin1 n9 n13 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n7 n8 vss vss ${nmos} ${width}
${prefix}10 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
R12 n8 vss 10k
${prefix}13 vb2 n10 n8 vss ${nmos} ${width}
${prefix}14 n10 n8 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 n10 vb2 vdd vdd ${pmos} ${mir}
.ends blk_at_1988
