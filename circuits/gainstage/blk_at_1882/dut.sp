* Adapted from Analog Circuits SKY130. analogtobi_1882, core. See docs/blocks.md.
.subckt blk_at_1882 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n13 vin2 n9 n12 ${pmos} ${mir}
${prefix}4 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n13 vss vss ${nmos} ${width}
${prefix}7 n11 n10 vss vss ${nmos} ${width}
${prefix}8 n13 n13 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 n7 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n8 vdd vdd ${pmos} ${mir}
R16 n10 vss 10k
${prefix}17 vb2 vb2 vss vss ${nmos} ${width}
${prefix}18 n8 vb2 n10 vss ${nmos} ${width}
.ends blk_at_1882
