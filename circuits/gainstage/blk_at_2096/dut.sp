* Adapted from Analog Circuits SKY130. analogtobi_2096, core. See docs/blocks.md.
.subckt blk_at_2096 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n10 vss vss ${nmos} ${width}
${prefix}3 n10 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n11 vin2 n9 n12 ${pmos} ${mir}
${prefix}7 n10 vin1 n9 n12 ${pmos} ${mir}
C8 vout1 n11 1p
${prefix}9 n6 n7 vss vss ${nmos} ${width}
${prefix}10 n6 n6 vdd vdd ${pmos} ${mir}
R11 n7 vss 10k
${prefix}12 vb1 n8 n7 vss ${nmos} ${width}
${prefix}13 n8 n7 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n8 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2096
