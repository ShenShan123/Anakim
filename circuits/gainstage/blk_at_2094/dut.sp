* Adapted from Analog Circuits SKY130. analogtobi_2094, core. See docs/blocks.md.
.subckt blk_at_2094 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n10 vss vss ${nmos} ${width}
${prefix}3 n10 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n11 vin2 n9 n12 ${pmos} ${mir}
${prefix}7 n10 vin1 n9 n12 ${pmos} ${mir}
C8 vout1 n11 1p
${prefix}9 n7 n8 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n8 vss vss ${nmos} ${width}
${prefix}12 n6 n8 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 vb1 vdd vdd ${pmos} ${mir}
R15 n8 n6 10k
.ends blk_at_2094
