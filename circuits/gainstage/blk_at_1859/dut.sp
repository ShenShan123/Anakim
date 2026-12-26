* Adapted from Analog Circuits SKY130. analogtobi_1859, core. See docs/blocks.md.
.subckt blk_at_1859 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n13 vin2 n9 n12 ${pmos} ${mir}
${prefix}4 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n13 vss vss ${nmos} ${width}
${prefix}7 n11 n10 vss vss ${nmos} ${width}
${prefix}8 n13 n13 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 n7 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n14 n8 vss vss ${nmos} ${width}
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n8 vss vss ${nmos} ${width}
${prefix}17 n6 n8 vss vss ${nmos} ${width}
${prefix}18 n8 n6 vdd vdd ${pmos} ${mir}
R19 vdd n8 10k
R20 vdd n6 10k
.ends blk_at_1859
