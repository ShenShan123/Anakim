* Adapted from Analog Circuits SKY130. analogtobi_1907, output. See docs/blocks.md.
.subckt blk_at_1907_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin1 n16 vss ${nmos} ${width}
${prefix}2 n13 vin2 n16 vss ${nmos} ${width}
${prefix}3 n16 n14 vss vss ${nmos} ${width}
${prefix}4 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n14 vss vss ${nmos} ${width}
${prefix}7 n13 n15 vss vss ${nmos} ${width}
${prefix}8 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n11 n15 vss ${nmos} ${width}
${prefix}11 n12 n9 n10 vss ${nmos} ${width}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n9 n9 n12 vss ${nmos} ${width}
${prefix}14 n15 n15 vss vss ${nmos} ${width}
${prefix}15 vb1 n12 vss vss ${nmos} ${width}
${prefix}16 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 vss n6 vout1 vss ${nmos} ${width}
${prefix}21 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}22 n6 n8 vss vss ${nmos} ${width}
${prefix}23 vdd n6 vout1 vdd ${pmos} ${mir}
R24 n7 n8 10k
R25 n8 n6 10k
R26 n6 vout1 10k
.ends blk_at_1907_output
