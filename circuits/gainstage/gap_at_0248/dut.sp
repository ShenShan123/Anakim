* Analog Circuits SKY130, analogtobi_0248. See docs/source-audit.md.
.subckt gap_at_0248 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 n5 ib1 vss ${nmos} ${width}
${prefix}2 n6 vin1 ib1 vss ${nmos} ${width}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
R5 n5 vss 10k
R6 vout1 n5 10k
.ends gap_at_0248
