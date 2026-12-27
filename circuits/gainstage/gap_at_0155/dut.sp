* Analog Circuits SKY130, analogtobi_0155. See docs/source-audit.md.
.subckt gap_at_0155 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n6 vin1 ib1 vss ${nmos} ${width}
R5 n6 ib1 10k
.ends gap_at_0155
