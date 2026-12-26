* Adapted from Analog Circuits SKY130. analogtobi_1800, core. See docs/blocks.md.
.subckt blk_at_1800 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n17 vin2 n11 n14 ${pmos} ${mir}
${prefix}2 n18 vin1 n11 n14 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb2 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n15 vdd ${pmos} ${mir}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n8 vss vss ${nmos} ${width}
${prefix}9 n17 n8 vss vss ${nmos} ${width}
${prefix}10 n13 n9 n18 vss ${nmos} ${width}
${prefix}11 vout1 n9 n17 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n10 vdd vdd ${pmos} ${mir}
R17 n12 vss 10k
${prefix}18 vb3 vb3 vss vss ${nmos} ${width}
${prefix}19 n10 vb3 n12 vss ${nmos} ${width}
.ends blk_at_1800
