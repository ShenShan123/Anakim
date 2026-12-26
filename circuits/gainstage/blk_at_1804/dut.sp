* Adapted from Analog Circuits SKY130. analogtobi_1804, core. See docs/blocks.md.
.subckt blk_at_1804 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n15 vin2 n10 n12 ${pmos} ${mir}
${prefix}2 n16 vin1 n10 n12 ${pmos} ${mir}
${prefix}3 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n11 vb3 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n13 vdd ${pmos} ${mir}
${prefix}6 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n16 vb2 vss vss ${nmos} ${width}
${prefix}9 n15 vb2 vss vss ${nmos} ${width}
${prefix}10 n11 n8 n16 vss ${nmos} ${width}
${prefix}11 vout1 n8 n15 vss ${nmos} ${width}
${prefix}12 n18 n8 vss vss ${nmos} ${width}
${prefix}13 n8 n8 n18 vss ${nmos} ${width}
${prefix}14 n8 n9 vdd vdd ${pmos} ${mir}
R15 vdd n17 10k
R16 n9 vss 10k
${prefix}17 n9 n9 n17 vdd ${pmos} ${mir}
.ends blk_at_1804
