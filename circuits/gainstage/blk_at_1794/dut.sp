* Adapted from Analog Circuits SKY130. analogtobi_1794, core. See docs/blocks.md.
.subckt blk_at_1794 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n16 n12 vss vss ${nmos} ${width}
${prefix}2 n14 n12 vss vss ${nmos} ${width}
${prefix}3 n12 n10 n16 vss ${nmos} ${width}
${prefix}4 vout1 n10 n14 vss ${nmos} ${width}
${prefix}5 n17 vin1 n9 vss ${nmos} ${width}
${prefix}6 n15 vin2 n9 vss ${nmos} ${width}
${prefix}7 n9 vb2 vss vss ${nmos} ${width}
${prefix}8 n12 vb3 n15 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n18 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n18 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb4 n11 vdd vdd ${pmos} ${mir}
R17 n13 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n11 vb4 n13 vss ${nmos} ${width}
.ends blk_at_1794
