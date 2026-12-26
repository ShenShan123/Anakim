* Adapted from Analog Circuits SKY130. analogtobi_2085, core. See docs/blocks.md.
.subckt blk_at_2085 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vin2 n10 n13 ${pmos} ${mir}
${prefix}7 n11 vin1 n10 n13 ${pmos} ${mir}
C8 vout1 n12 1p
${prefix}9 n8 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n14 n9 vss vss ${nmos} ${width}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n14 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n9 vss vss ${nmos} ${width}
${prefix}16 n7 n9 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n9 vb2 vdd vdd ${pmos} ${mir}
R19 n9 n7 10k
.ends blk_at_2085
