* Adapted from Analog Circuits SKY130. analogtobi_2137, core. See docs/blocks.md.
.subckt blk_at_2137 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n8 vss vss ${nmos} ${width}
${prefix}2 n8 n8 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n5 n9 ${pmos} ${mir}
${prefix}4 n8 vin1 n5 n9 ${pmos} ${mir}
${prefix}5 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 n7 vss vss ${nmos} ${width}
${prefix}7 n6 n6 vdd vdd ${pmos} ${mir}
R8 vdd n7 10k
${prefix}9 n10 n7 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n10 vdd vdd ${pmos} ${mir}
.ends blk_at_2137
