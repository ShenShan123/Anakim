* Adapted from Analog Circuits SKY130. analogtobi_1793, core. See docs/blocks.md.
.subckt blk_at_1793 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n15 n12 vss vss ${nmos} ${width}
${prefix}2 n13 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n15 vss ${nmos} ${width}
${prefix}4 vout1 n10 n13 vss ${nmos} ${width}
${prefix}5 n16 vin1 n9 vss ${nmos} ${width}
${prefix}6 n14 vin2 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n12 vb3 n14 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n16 vdd ${pmos} ${mir}
${prefix}10 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n17 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n17 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n11 n12 vb4 vss ${nmos} ${width}
${prefix}17 n12 vb4 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_1793
