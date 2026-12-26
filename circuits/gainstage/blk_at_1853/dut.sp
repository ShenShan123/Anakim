* Adapted from Analog Circuits SKY130. analogtobi_1853, core. See docs/blocks.md.
.subckt blk_at_1853 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n14 vin2 n10 n13 ${pmos} ${mir}
${prefix}4 n11 vin1 n10 n13 ${pmos} ${mir}
${prefix}5 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n14 n14 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vss vss ${nmos} ${width}
${prefix}12 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
R14 n8 vss 10k
${prefix}15 vb2 n9 n8 vss ${nmos} ${width}
${prefix}16 n9 n8 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n9 vb2 vdd vdd ${pmos} ${mir}
.ends blk_at_1853
