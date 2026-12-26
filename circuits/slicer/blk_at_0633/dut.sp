* Adapted from Analog Circuits SKY130. analogtobi_0633, core. See docs/blocks.md.
.subckt blk_at_0633 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 ib1 vss vss ${nmos} ${width}
${prefix}3 ib1 ib1 vss vss ${nmos} ${width}
${prefix}4 n7 ib1 vss vss ${nmos} ${width}
${prefix}5 n8 n9 n7 vss ${nmos} ${width}
${prefix}6 n6 vin1 n7 vss ${nmos} ${width}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}13 n6 n6 vdd vdd ${pmos} ${mir}
R14 n9 vb1 10k
.ends blk_at_0633
