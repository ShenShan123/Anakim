* Analog Circuits SKY130, analogtobi_0337. See docs/source-audit.md.
.subckt gap_at_0337 ib1 vdd vin1 vout1 vss
${prefix}1 vdd n6 vout1 vss ${nmos} ${width}
${prefix}2 n6 vout1 ib1 vss ${nmos} ${width}
${prefix}3 n5 vin1 ib1 vss ${nmos} ${width}
${prefix}4 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n5 vdd vdd ${pmos} ${mir}
R6 vout1 vss 10k
C7 vout1 vss 1p
R8 n6 vss 10k
.ends gap_at_0337
