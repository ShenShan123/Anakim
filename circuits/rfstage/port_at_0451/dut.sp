* Analog Circuits SKY130, analogtobi_0451. See docs/source-audit.md.
.subckt port_at_0451 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vin1 vss ${nmos} ${width}
${prefix}2 n5 vout1 vdd vdd ${pmos} ${mir}
R3 n5 vout1 10k
.ends port_at_0451
