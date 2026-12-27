* Analog Circuits SKY130, analogtobi_0453. See docs/source-audit.md.
.subckt port_at_0453 vb1 vdd vin1 vout1 vss
${prefix}1 n5 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 vin1 vss ${nmos} ${width}
R4 n5 vout1 10k
.ends port_at_0453
