* Analog Circuits SKY130, analogtobi_0488. See docs/source-audit.md.
.subckt port_at_0488 vdd vin1 vout1 vss
R1 vin1 vss 10k
R2 vdd vout1 10k
${prefix}3 vout1 vin1 vss vss ${nmos} ${width}
${prefix}4 vin1 vout1 vdd vdd ${pmos} ${mir}
.ends port_at_0488
