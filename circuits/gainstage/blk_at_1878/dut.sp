* Adapted from Analog Circuits SKY130. analogtobi_1878, core. See docs/blocks.md.
.subckt blk_at_1878 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n14 vin2 n10 n13 ${pmos} ${mir}
${prefix}4 n11 vin1 n10 n13 ${pmos} ${mir}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n14 n14 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 n8 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb2 vss vss ${nmos} ${width}
${prefix}15 n7 vb2 vss vss ${nmos} ${width}
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n9 vdd vdd ${pmos} ${mir}
R18 vb2 n7 10k
.ends blk_at_1878
