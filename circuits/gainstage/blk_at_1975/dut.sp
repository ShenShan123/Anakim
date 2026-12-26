* Adapted from Analog Circuits SKY130. analogtobi_1975, core. See docs/blocks.md.
.subckt blk_at_1975 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n9 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n11 n12 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n13 vdd ${pmos} ${mir}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 vb1 n14 vss vss ${nmos} ${width}
${prefix}10 n14 n14 vss vss ${nmos} ${width}
${prefix}11 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 vb2 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1975
