* Adapted from Analog Circuits SKY130. analogtobi_1784, core. See docs/blocks.md.
.subckt blk_at_1784 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 n16 n13 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n11 n16 vss ${nmos} ${width}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n17 vin1 n9 vss ${nmos} ${width}
${prefix}6 n15 vin2 n9 vss ${nmos} ${width}
${prefix}7 n9 n10 vss vss ${nmos} ${width}
${prefix}8 n13 vb2 n15 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb3 vss vss ${nmos} ${width}
${prefix}16 n8 vb3 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb3 n12 vdd vdd ${pmos} ${mir}
R19 vb3 n8 10k
.ends blk_at_1784
