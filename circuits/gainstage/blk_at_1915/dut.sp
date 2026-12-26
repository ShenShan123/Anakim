* Adapted from Analog Circuits SKY130. analogtobi_1915, core. See docs/blocks.md.
.subckt blk_at_1915 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}2 n5 vin2 n8 vss ${nmos} ${width}
${prefix}3 n8 n6 vss vss ${nmos} ${width}
${prefix}4 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}5 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}6 n5 n6 vss vss ${nmos} ${width}
${prefix}7 n6 n6 vss vss ${nmos} ${width}
${prefix}8 n9 n7 vss vss ${nmos} ${width}
${prefix}9 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
R12 vdd n7 10k
${prefix}13 n7 n7 vss vss ${nmos} ${width}
.ends blk_at_1915
