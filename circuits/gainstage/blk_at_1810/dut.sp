* Adapted from Analog Circuits SKY130. analogtobi_1810, core. See docs/blocks.md.
.subckt blk_at_1810 vdd vin1 vin2 vout1 vss
${prefix}1 n11 n11 vss vss ${nmos} ${width}
${prefix}2 vout1 n11 vss vss ${nmos} ${width}
${prefix}3 n9 vin1 n8 vss ${nmos} ${width}
${prefix}4 n7 vin2 n8 vss ${nmos} ${width}
${prefix}5 n8 n5 vss vss ${nmos} ${width}
${prefix}6 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n5 n5 vss vss ${nmos} ${width}
${prefix}11 n5 n6 vdd vdd ${pmos} ${mir}
R12 vdd n10 10k
R13 n6 vss 10k
${prefix}14 n6 n6 n10 vdd ${pmos} ${mir}
.ends blk_at_1810
