* Analog Circuits SKY130, analogtobi_0449. See docs/source-audit.md.
.subckt port_at_0449 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 n4 vout1 vdd vdd ${pmos} ${mir}
R3 n4 vout1 10k
.ends port_at_0449
