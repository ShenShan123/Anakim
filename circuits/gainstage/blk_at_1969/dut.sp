* Adapted from Analog Circuits SKY130. analogtobi_1969, core. See docs/blocks.md.
.subckt blk_at_1969 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n9 vss ${nmos} ${width}
${prefix}2 n8 vin2 n9 vss ${nmos} ${width}
${prefix}3 n9 n6 vss vss ${nmos} ${width}
${prefix}4 n8 n10 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n12 vdd ${pmos} ${mir}
${prefix}6 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n6 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 n7 vss 10k
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
.ends blk_at_1969
