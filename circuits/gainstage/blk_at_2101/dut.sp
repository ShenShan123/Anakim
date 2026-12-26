* Adapted from Analog Circuits SKY130. analogtobi_2101, core. See docs/blocks.md.
.subckt blk_at_2101 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 n9 vss vss ${nmos} ${width}
${prefix}3 n9 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vin2 n8 n11 ${pmos} ${mir}
${prefix}7 n9 vin1 n8 n11 ${pmos} ${mir}
C8 vout1 n10 1p
${prefix}9 n6 n7 vss vss ${nmos} ${width}
${prefix}10 n6 n6 vdd vdd ${pmos} ${mir}
R11 n5 vss 10k
R12 vdd n7 10k
${prefix}13 n7 n7 n5 vss ${nmos} ${width}
.ends blk_at_2101
