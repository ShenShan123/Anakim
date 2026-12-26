* Adapted from Analog Circuits SKY130. analogtobi_1867, core. See docs/blocks.md.
.subckt blk_at_1867 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n11 vin2 n7 n10 ${pmos} ${mir}
${prefix}4 n8 vin1 n7 n10 ${pmos} ${mir}
${prefix}5 n7 n5 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n11 vss vss ${nmos} ${width}
${prefix}7 n9 n8 vss vss ${nmos} ${width}
${prefix}8 n11 n11 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vss vss ${nmos} ${width}
${prefix}10 n5 n6 vss vss ${nmos} ${width}
${prefix}11 n5 n5 vdd vdd ${pmos} ${mir}
R12 vdd n6 10k
${prefix}13 n11 n6 vss vss ${nmos} ${width}
${prefix}14 n6 n6 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n6 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_1867
