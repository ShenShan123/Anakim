* Analog Circuits SKY130, analogtobi_0956. See docs/source-audit.md.
.subckt port_at_0956 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 ib1 vss vss ${nmos} ${width}
${prefix}2 vin1 ib1 vss vss ${nmos} ${width}
${prefix}3 ib1 vb1 vin1 vdd ${pmos} ${mir}
R4 vdd vout1 10k
R5 vdd vin1 10k
.ends port_at_0956
