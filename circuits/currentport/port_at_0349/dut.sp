* Analog Circuits SKY130, analogtobi_0349. See docs/source-audit.md.
.subckt port_at_0349 ib1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 ib1 vdd vdd ${pmos} ${mir}
C4 vout1 vss 1p
C5 vin1 vout1 1p
.ends port_at_0349
