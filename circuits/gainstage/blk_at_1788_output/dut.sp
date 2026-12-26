* Adapted from Analog Circuits SKY130. analogtobi_1788, output. See docs/blocks.md.
.subckt blk_at_1788_output vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n19 n15 vss vss ${nmos} ${width}
${prefix}2 n17 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n13 n19 vss ${nmos} ${width}
${prefix}4 n9 n13 n17 vss ${nmos} ${width}
${prefix}5 n20 vin1 n11 vss ${nmos} ${width}
${prefix}6 n18 vin2 n11 vss ${nmos} ${width}
${prefix}7 n11 n12 vss vss ${nmos} ${width}
${prefix}8 n15 vb2 n18 vdd ${pmos} ${mir}
${prefix}9 n9 vb2 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n13 n12 vss ${nmos} ${width}
${prefix}13 n12 n12 vss vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n14 vdd vdd ${pmos} ${mir}
R17 n16 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n14 vb3 n16 vss ${nmos} ${width}
${prefix}20 vss n8 vout1 vss ${nmos} ${width}
${prefix}21 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}22 n8 n10 vss vss ${nmos} ${width}
${prefix}23 vdd n8 vout1 vdd ${pmos} ${mir}
R24 n9 n10 10k
R25 n10 n8 10k
R26 n8 vout1 10k
.ends blk_at_1788_output
