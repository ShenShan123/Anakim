* Adapted from Analog Circuits SKY130. analogtobi_1003, core. See docs/blocks.md.
.subckt blk_at_1003 ib1 vdd vin1 vout1 vss
${prefix}1 n6 ib1 n12 vdd ${pmos} ${mir}
${prefix}2 n9 ib1 n13 vdd ${pmos} ${mir}
${prefix}3 n5 ib1 n14 vdd ${pmos} ${mir}
${prefix}4 n7 n5 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n5 vdd vdd ${pmos} ${mir}
${prefix}6 n13 n5 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n5 vdd vdd ${pmos} ${mir}
R8 n9 n8 10k
R9 n6 n9 10k
R10 n9 vin1 10k
R11 n5 ib1 10k
${prefix}12 vout1 n7 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vss vss ${nmos} ${width}
${prefix}14 n10 n8 vss vss ${nmos} ${width}
${prefix}15 n11 n8 vss vss ${nmos} ${width}
${prefix}16 n6 n9 n10 vss ${nmos} ${width}
${prefix}17 n8 n9 n11 vss ${nmos} ${width}
${prefix}18 vdd n6 vout1 vss ${nmos} ${width}
.ends blk_at_1003
