* Adapted from Analog Circuits SKY130. analogtobi_1814, core. See docs/blocks.md.
.subckt blk_at_1814 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 vout1 n13 vss vss ${nmos} ${width}
${prefix}3 n12 vin1 n11 vss ${nmos} ${width}
${prefix}4 n9 vin2 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 vb2 vb1 vss ${nmos} ${width}
${prefix}13 vb2 vb1 vss vss ${nmos} ${width}
${prefix}14 vb1 n10 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n8 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1814
