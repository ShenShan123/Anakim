* Analog Circuits SKY130, analogtobi_1089. See docs/source-audit.md.
.subckt port_at_1089 ib1 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n12 vb2 vin1 vdd ${pmos} ${mir}
${prefix}2 vout1 n8 n9 vdd ${pmos} ${mir}
${prefix}3 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n11 vdd vdd ${pmos} ${mir}
R7 n8 vout1 10k
R8 n11 n10 10k
C9 n8 vin1 1p
C10 n9 vss 1p
${prefix}11 n12 n12 vss vss ${nmos} ${width}
${prefix}12 vout1 n12 vss vss ${nmos} ${width}
${prefix}13 vout1 n8 vss vss ${nmos} ${width}
${prefix}14 n7 vb1 vin1 vss ${nmos} ${width}
.ends port_at_1089
