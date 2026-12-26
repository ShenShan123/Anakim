* Adapted from Analog Circuits SKY130. analogtobi_1983, core. See docs/blocks.md.
.subckt blk_at_1983 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n8 n11 ${pmos} ${mir}
${prefix}2 n9 vin1 n8 n11 ${pmos} ${mir}
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n10 n13 vss ${nmos} ${width}
${prefix}5 n9 n10 n12 vss ${nmos} ${width}
${prefix}6 n13 n9 vss vss ${nmos} ${width}
${prefix}7 n12 n9 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n6 n7 vss vss ${nmos} ${width}
${prefix}10 vb1 n6 vdd vdd ${pmos} ${mir}
${prefix}11 n6 n6 vdd vdd ${pmos} ${mir}
R12 vdd n7 10k
${prefix}13 n14 n7 vss vss ${nmos} ${width}
${prefix}14 n7 n7 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n14 vdd vdd ${pmos} ${mir}
.ends blk_at_1983
