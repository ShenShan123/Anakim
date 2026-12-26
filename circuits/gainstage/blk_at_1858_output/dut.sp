* Adapted from Analog Circuits SKY130. analogtobi_1858, output. See docs/blocks.md.
.subckt blk_at_1858_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n15 vin2 n11 n14 ${pmos} ${mir}
${prefix}4 n12 vin1 n11 n14 ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n15 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n9 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n16 n10 vss vss ${nmos} ${width}
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
R16 vdd n10 10k
${prefix}17 n15 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}20 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}21 vss n6 vout1 vss ${nmos} ${width}
${prefix}22 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}23 n6 n8 vss vss ${nmos} ${width}
${prefix}24 vdd n6 vout1 vdd ${pmos} ${mir}
R25 n7 n8 10k
R26 n8 n6 10k
R27 n6 vout1 10k
.ends blk_at_1858_output
