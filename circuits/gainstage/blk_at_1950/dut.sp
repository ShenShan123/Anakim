* Adapted from Analog Circuits SKY130. analogtobi_1950, core. See docs/blocks.md.
.subckt blk_at_1950 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}2 n10 vin2 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 vb1 n9 vss vss ${nmos} ${width}
${prefix}10 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n9 vss vss ${nmos} ${width}
${prefix}13 n7 n9 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb2 vdd vdd ${pmos} ${mir}
R16 n9 n7 10k
.ends blk_at_1950
