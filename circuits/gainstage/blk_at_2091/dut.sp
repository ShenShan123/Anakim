* Adapted from Analog Circuits SKY130. analogtobi_2091, core. See docs/blocks.md.
.subckt blk_at_2091 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n9 n8 vss vss ${nmos} ${width}
${prefix}3 n8 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n5 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vin2 n7 n10 ${pmos} ${mir}
${prefix}7 n8 vin1 n7 n10 ${pmos} ${mir}
C8 vout1 n9 1p
${prefix}9 n5 n6 vss vss ${nmos} ${width}
${prefix}10 n5 n5 vdd vdd ${pmos} ${mir}
R11 vdd n6 10k
${prefix}12 n11 n6 vss vss ${nmos} ${width}
${prefix}13 n6 n6 vss vss ${nmos} ${width}
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n6 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_2091
