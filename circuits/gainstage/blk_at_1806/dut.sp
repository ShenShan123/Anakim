* Adapted from Analog Circuits SKY130. analogtobi_1806, core. See docs/blocks.md.
.subckt blk_at_1806 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n17 vin2 n11 n14 ${pmos} ${mir}
${prefix}2 n18 vin1 n11 n14 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n13 vb3 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n15 vdd ${pmos} ${mir}
${prefix}6 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 vb2 vss vss ${nmos} ${width}
${prefix}9 n17 vb2 vss vss ${nmos} ${width}
${prefix}10 n13 n9 n18 vss ${nmos} ${width}
${prefix}11 vout1 n9 n17 vss ${nmos} ${width}
${prefix}12 n19 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 n19 vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 vb4 n10 vdd vdd ${pmos} ${mir}
R17 n12 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n10 vb4 n12 vss ${nmos} ${width}
.ends blk_at_1806
