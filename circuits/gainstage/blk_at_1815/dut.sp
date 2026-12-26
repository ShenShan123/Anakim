* Adapted from Analog Circuits SKY130. analogtobi_1815, core. See docs/blocks.md.
.subckt blk_at_1815 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n11 n11 vss vss ${nmos} ${width}
${prefix}2 vout1 n11 vss vss ${nmos} ${width}
${prefix}3 n10 vin1 n9 vss ${nmos} ${width}
${prefix}4 n8 vin2 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 vb1 n7 vss vss ${nmos} ${width}
${prefix}12 n6 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 vdd n7 10k
${prefix}15 n11 n7 vss vss ${nmos} ${width}
${prefix}16 n7 n7 vss vss ${nmos} ${width}
${prefix}17 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}18 n7 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_1815
