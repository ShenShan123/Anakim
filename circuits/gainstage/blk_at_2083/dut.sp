* Adapted from Analog Circuits SKY130. analogtobi_2083, core. See docs/blocks.md.
.subckt blk_at_2083 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n10 vss vss ${nmos} ${width}
${prefix}3 n10 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n11 vin2 n9 n12 ${pmos} ${mir}
${prefix}7 n10 vin1 n9 n12 ${pmos} ${mir}
C8 vout1 n11 1p
${prefix}9 n7 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n13 n8 vss vss ${nmos} ${width}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n8 n8 vss vss ${nmos} ${width}
${prefix}16 n6 n8 vss vss ${nmos} ${width}
${prefix}17 n8 n6 vdd vdd ${pmos} ${mir}
R18 vdd n8 10k
R19 vdd n6 10k
.ends blk_at_2083
