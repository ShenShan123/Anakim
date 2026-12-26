* Adapted from Analog Circuits SKY130. analogtobi_1002, core. See docs/blocks.md.
.subckt blk_at_1002 ib1 vdd vin1 vout1 vss
${prefix}1 n6 ib1 vdd vdd ${pmos} ${mir}
${prefix}2 n5 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n7 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n6 vss vss ${nmos} ${width}
${prefix}6 n6 n6 vss vss ${nmos} ${width}
${prefix}7 n5 n7 vss vss ${nmos} ${width}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 vdd n5 vout1 vss ${nmos} ${width}
R10 n5 n7 10k
R11 n7 vin1 10k
.ends blk_at_1002
