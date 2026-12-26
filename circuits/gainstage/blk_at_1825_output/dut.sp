* Adapted from Analog Circuits SKY130. analogtobi_1825, output. See docs/blocks.md.
.subckt blk_at_1825_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 n7 n14 vss vss ${nmos} ${width}
${prefix}3 n13 vin1 n12 vss ${nmos} ${width}
${prefix}4 n11 vin2 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n15 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
R16 vdd n10 10k
${prefix}17 n14 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}20 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}21 vss n6 vout1 vss ${nmos} ${width}
${prefix}22 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}23 n6 n8 vss vss ${nmos} ${width}
${prefix}24 vdd n6 vout1 vdd ${pmos} ${mir}
R25 n7 n8 10k
R26 n8 n6 10k
R27 n6 vout1 10k
.ends blk_at_1825_output
