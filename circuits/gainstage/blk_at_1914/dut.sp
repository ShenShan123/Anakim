* Adapted from Analog Circuits SKY130. analogtobi_1914, core. See docs/blocks.md.
.subckt blk_at_1914 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n7 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vss vss ${nmos} ${width}
${prefix}8 n11 n9 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n9 vss vss ${nmos} ${width}
${prefix}13 n6 n9 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb1 vdd vdd ${pmos} ${mir}
R16 n9 n6 10k
.ends blk_at_1914
