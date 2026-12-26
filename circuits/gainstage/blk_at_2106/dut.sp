* Adapted from Analog Circuits SKY130. analogtobi_2106, core. See docs/blocks.md.
.subckt blk_at_2106 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vin2 n10 n13 ${pmos} ${mir}
${prefix}7 n11 vin1 n10 n13 ${pmos} ${mir}
C8 vout1 n12 1p
${prefix}9 n7 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n8 vdd vdd ${pmos} ${mir}
R13 vb2 vss 10k
${prefix}14 n8 n9 vb2 vss ${nmos} ${width}
${prefix}15 n9 vb2 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_2106
