* Analog Circuits SKY130, analogtobi_0452. See docs/source-audit.md.
.subckt port_at_0452 vb1 vdd vin1 vout1 vss
${prefix}1 vdd vdd vout1 vss ${nmos} ${width}
${prefix}2 vout1 vb1 vin1 vss ${nmos} ${mir}
R3 vin1 vss 10k
.ends port_at_0452
