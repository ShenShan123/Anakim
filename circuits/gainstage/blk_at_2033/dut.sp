* Adapted from Analog Circuits SKY130. analogtobi_2033, core. See docs/blocks.md.
.subckt blk_at_2033 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n7 vss vss ${nmos} ${width}
${prefix}2 n5 vin1 n9 vss ${nmos} ${width}
${prefix}3 n6 vin2 n9 vss ${nmos} ${width}
${prefix}4 n9 n7 vss vss ${nmos} ${width}
${prefix}5 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n5 vdd vdd ${pmos} ${mir}
C8 vout1 n5 1p
${prefix}9 n7 n7 vss vss ${nmos} ${width}
${prefix}10 n7 n8 vdd vdd ${pmos} ${mir}
R11 vdd n10 10k
R12 n8 vss 10k
${prefix}13 n8 n8 n10 vdd ${pmos} ${mir}
.ends blk_at_2033
