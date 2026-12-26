* Adapted from Analog Circuits SKY130. analogtobi_1790, core. See docs/blocks.md.
.subckt blk_at_1790 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n16 n13 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n11 n16 vss ${nmos} ${width}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n17 vin1 n10 vss ${nmos} ${width}
${prefix}6 n15 vin2 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n13 vb3 n15 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n17 vdd ${pmos} ${mir}
${prefix}10 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n18 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n18 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb4 vss vss ${nmos} ${width}
${prefix}16 n9 vb4 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n12 vdd vdd ${pmos} ${mir}
R19 vb4 n9 10k
.ends blk_at_1790
