* Adapted from Analog Circuits SKY130. analogtobi_1799, core. See docs/blocks.md.
.subckt blk_at_1799 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n16 vin2 n11 n13 ${pmos} ${mir}
${prefix}2 n17 vin1 n11 n13 ${pmos} ${mir}
${prefix}3 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb2 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n14 vdd ${pmos} ${mir}
${prefix}6 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n8 vss vss ${nmos} ${width}
${prefix}9 n16 n8 vss vss ${nmos} ${width}
${prefix}10 n12 n9 n17 vss ${nmos} ${width}
${prefix}11 vout1 n9 n16 vss ${nmos} ${width}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
R15 vb3 vss 10k
${prefix}16 n10 n11 vb3 vss ${nmos} ${width}
${prefix}17 n11 vb3 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n10 vdd vdd ${pmos} ${mir}
.ends blk_at_1799
