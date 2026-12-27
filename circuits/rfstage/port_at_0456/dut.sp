* Analog Circuits SKY130, analogtobi_0456. See docs/source-audit.md.
.subckt port_at_0456 vb1 vdd vin1 vout1 vss
R1 vin1 vss 10k
R2 vdd vout1 10k
${prefix}3 vout1 vb1 vin1 vss ${nmos} ${width}
${prefix}4 vin1 vout1 vdd vdd ${pmos} ${mir}
.ends port_at_0456
