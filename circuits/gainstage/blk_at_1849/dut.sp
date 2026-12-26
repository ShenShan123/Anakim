* Adapted from Analog Circuits SKY130. analogtobi_1849, core. See docs/blocks.md.
.subckt blk_at_1849 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n13 vin2 n9 n12 ${pmos} ${mir}
${prefix}4 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n13 vss vss ${nmos} ${width}
${prefix}7 n11 n10 vss vss ${nmos} ${width}
${prefix}8 n13 n13 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vss vss ${nmos} ${width}
${prefix}12 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n6 n8 vss vss ${nmos} ${width}
${prefix}16 n8 n6 vdd vdd ${pmos} ${mir}
R17 vdd n8 10k
R18 vdd n6 10k
.ends blk_at_1849
