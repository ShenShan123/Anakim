* Adapted from Analog Circuits SKY130. analogtobi_1011, core. See docs/blocks.md.
.subckt blk_at_1011 vb1 vb2 vb3 vb4 vb5 vb6 vcm1 vdd vin1 vin2 vout1 vss
${prefix}1 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 n18 vcm1 n15 vdd ${pmos} ${mir}
${prefix}3 vss vout1 n15 vdd ${pmos} ${mir}
${prefix}4 n14 vb2 n17 vdd ${pmos} ${mir}
${prefix}5 n13 vb2 n16 vdd ${pmos} ${mir}
${prefix}6 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 n17 vb1 vdd vdd ${pmos} ${mir}
R8 n14 vout1 10k
R9 vout1 n13 10k
${prefix}10 n20 n18 vss vss ${nmos} ${width}
${prefix}11 n13 vb5 n20 vss ${nmos} ${width}
${prefix}12 n19 n18 vss vss ${nmos} ${width}
${prefix}13 n14 vb5 n19 vss ${nmos} ${width}
${prefix}14 n12 vb3 vss vss ${nmos} ${width}
${prefix}15 n16 vin1 n12 vss ${nmos} ${width}
${prefix}16 n17 vin2 n12 vss ${nmos} ${width}
${prefix}17 n18 n18 vss vss ${nmos} ${width}
${prefix}18 n21 vb6 vss vss ${nmos} ${width}
${prefix}19 n22 vb6 vss vss ${nmos} ${width}
${prefix}20 n13 vb4 n22 vss ${nmos} ${width}
${prefix}21 n14 vb4 n21 vss ${nmos} ${width}
.ends blk_at_1011
