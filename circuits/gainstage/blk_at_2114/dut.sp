* Adapted from Analog Circuits SKY130. analogtobi_2114, core. See docs/blocks.md.
.subckt blk_at_2114 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vin2 n10 n13 ${pmos} ${mir}
${prefix}7 n11 vin1 n10 n13 ${pmos} ${mir}
C8 vout1 n12 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n8 n14 vss vss ${nmos} ${width}
${prefix}11 n14 n14 vss vss ${nmos} ${width}
${prefix}12 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb2 vss vss ${nmos} ${width}
${prefix}16 n7 vb2 vss vss ${nmos} ${width}
${prefix}17 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n9 vdd vdd ${pmos} ${mir}
R19 vb2 n7 10k
.ends blk_at_2114
