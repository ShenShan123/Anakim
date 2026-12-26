* Adapted from Analog Circuits SKY130. analogtobi_2072, core. See docs/blocks.md.
.subckt blk_at_2072 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 n9 vss vss ${nmos} ${width}
${prefix}3 n9 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vin2 n8 n11 ${pmos} ${mir}
${prefix}7 n9 vin1 n8 n11 ${pmos} ${mir}
C8 vout1 n10 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n6 n7 vss vss ${nmos} ${width}
${prefix}11 vb1 n6 vdd vdd ${pmos} ${mir}
${prefix}12 n6 n6 vdd vdd ${pmos} ${mir}
R13 vdd n7 10k
${prefix}14 n12 n7 vss vss ${nmos} ${width}
${prefix}15 n7 n7 vss vss ${nmos} ${width}
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n7 n12 vdd vdd ${pmos} ${mir}
.ends blk_at_2072
