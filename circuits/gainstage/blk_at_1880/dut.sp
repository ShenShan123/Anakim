* Adapted from Analog Circuits SKY130. analogtobi_1880, core. See docs/blocks.md.
.subckt blk_at_1880 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n13 vin2 n8 n11 ${pmos} ${mir}
${prefix}4 n9 vin1 n8 n11 ${pmos} ${mir}
${prefix}5 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n13 vss vss ${nmos} ${width}
${prefix}7 n10 n9 vss vss ${nmos} ${width}
${prefix}8 n13 n13 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 n6 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n7 vdd vdd ${pmos} ${mir}
R14 vdd n12 10k
R15 n7 vss 10k
${prefix}16 n7 n7 n12 vdd ${pmos} ${mir}
.ends blk_at_1880
