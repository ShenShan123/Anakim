* Analog Circuits SKY130, analogtobi_0454. See docs/source-audit.md.
.subckt port_at_0454 ib1 vb1 vdd vin1 vout1 vss
R1 vout1 ib1 10k
${prefix}2 vdd vdd ib1 vss ${nmos} ${width}
${prefix}3 vout1 vb1 vin1 vdd ${pmos} ${mir}
.ends port_at_0454
