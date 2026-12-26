* Adapted from Analog Circuits SKY130. analogtobi_1835, core. See docs/blocks.md.
.subckt blk_at_1835 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 vout1 n13 vss vss ${nmos} ${width}
${prefix}3 n12 vin1 n11 vss ${nmos} ${width}
${prefix}4 n10 vin2 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb2 vss vss ${nmos} ${width}
${prefix}15 n7 vb2 vss vss ${nmos} ${width}
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n9 vdd vdd ${pmos} ${mir}
R18 vb2 n7 10k
.ends blk_at_1835
