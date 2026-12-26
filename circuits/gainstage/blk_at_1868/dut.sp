* Adapted from Analog Circuits SKY130. analogtobi_1868, core. See docs/blocks.md.
.subckt blk_at_1868 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n12 vin2 n8 n11 ${pmos} ${mir}
${prefix}4 n9 vin1 n8 n11 ${pmos} ${mir}
${prefix}5 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n12 vss vss ${nmos} ${width}
${prefix}7 n10 n9 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 n6 n7 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vss vss ${nmos} ${width}
${prefix}13 n5 n7 vss vss ${nmos} ${width}
${prefix}14 n7 n5 vdd vdd ${pmos} ${mir}
R15 vdd n7 10k
R16 vdd n5 10k
.ends blk_at_1868
