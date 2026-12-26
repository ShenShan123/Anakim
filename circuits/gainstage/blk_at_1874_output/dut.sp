* Adapted from Analog Circuits SKY130. analogtobi_1874, output. See docs/blocks.md.
.subckt blk_at_1874_output vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n16 vin2 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vin1 n12 n15 ${pmos} ${mir}
${prefix}5 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n16 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n10 n11 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vss vss ${nmos} ${width}
${prefix}13 n13 n9 vss vss ${nmos} ${width}
${prefix}14 vb1 n11 n13 vss ${nmos} ${width}
${prefix}15 n11 n11 vss vss ${nmos} ${width}
${prefix}16 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 vss n6 vout1 vss ${nmos} ${width}
${prefix}20 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}21 n6 n8 vss vss ${nmos} ${width}
${prefix}22 vdd n6 vout1 vdd ${pmos} ${mir}
R23 n7 n8 10k
R24 n8 n6 10k
R25 n6 vout1 10k
.ends blk_at_1874_output
