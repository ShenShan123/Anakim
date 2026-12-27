* Analog Circuits SKY130, analogtobi_0366. See docs/source-audit.md.
.subckt gap_at_0366 ib1 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 ib1 vss vss ${nmos} ${width}
${prefix}2 n16 vin2 n11 vss ${nmos} ${width}
${prefix}3 n17 vin1 n11 vss ${nmos} ${width}
${prefix}4 vout1 ib1 vss vss ${nmos} ${width}
${prefix}5 n11 vb4 vss vss ${nmos} ${width}
${prefix}6 n13 vb1 n17 vss ${nmos} ${width}
${prefix}7 n12 vb1 n16 vss ${nmos} ${width}
${prefix}8 n18 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 n19 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n12 vb2 n18 n18 ${pmos} ${mir}
${prefix}11 n13 vb2 n19 n19 ${pmos} ${mir}
${prefix}12 vout2 n12 vdd vdd ${pmos} ${mir}
${prefix}13 vout1 n13 vdd vdd ${pmos} ${mir}
R14 vout1 n14 10k
R15 n15 vout2 10k
R16 vout1 ib1 10k
R17 ib1 vout2 10k
C18 n14 n13 1p
C19 n12 n15 1p
.ends gap_at_0366
