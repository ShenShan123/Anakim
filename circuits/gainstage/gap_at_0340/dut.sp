* Analog Circuits SKY130, analogtobi_0340. See docs/source-audit.md.
.subckt gap_at_0340 ib1 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 vin1 ib1 vss ${nmos} ${width}
${prefix}2 n15 vb1 n11 vss ${nmos} ${width}
${prefix}3 n16 vb1 n14 vss ${nmos} ${width}
${prefix}4 n14 vin2 ib1 vss ${nmos} ${width}
${prefix}5 vout1 vb4 vss vss ${nmos} ${width}
${prefix}6 vout2 vb4 vss vss ${nmos} ${width}
C7 vout1 vss 1p
C8 vout2 vss 1p
${prefix}9 n15 vb2 n12 vdd ${pmos} ${mir}
${prefix}10 n16 vb2 n13 vdd ${pmos} ${mir}
${prefix}11 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}13 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}14 vout2 n16 vdd vdd ${pmos} ${mir}
.ends gap_at_0340
