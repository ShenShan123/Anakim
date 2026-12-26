* Adapted from Analog Circuits SKY130. analogtobi_1010, core. See docs/blocks.md.
.subckt blk_at_1010 vb1 vb2 vb3 vb4 vcm1 vdd vin1 vin2 vout1 vss
${prefix}1 n19 vcm1 n14 vdd ${pmos} ${mir}
${prefix}2 n13 vout1 n14 vdd ${pmos} ${mir}
${prefix}3 n12 vb2 n16 vdd ${pmos} ${mir}
${prefix}4 n11 vb2 n15 vdd ${pmos} ${mir}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 n15 vb1 vdd vdd ${pmos} ${mir}
R8 n12 vout1 10k
R9 vout1 n11 10k
${prefix}10 n10 vb3 vss vss ${nmos} ${width}
${prefix}11 n15 vin1 n10 vss ${nmos} ${width}
${prefix}12 n16 vin2 n10 vss ${nmos} ${width}
${prefix}13 n19 n13 vss vss ${nmos} ${width}
${prefix}14 n13 n13 vss vss ${nmos} ${width}
${prefix}15 n17 n19 vss vss ${nmos} ${width}
${prefix}16 n18 n19 vss vss ${nmos} ${width}
${prefix}17 n11 vb4 n18 vss ${nmos} ${width}
${prefix}18 n12 vb4 n17 vss ${nmos} ${width}
C19 n11 n19 1p
C20 n12 n19 1p
.ends blk_at_1010
