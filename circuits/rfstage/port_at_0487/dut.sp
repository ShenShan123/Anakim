* Analog Circuits SKY130, analogtobi_0487. See docs/source-audit.md.
.subckt port_at_0487 vdd vin1 vout1 vss
R1 vdd vout1 10k
R2 vin1 vss 10k
${prefix}3 vdd vout1 vin1 vss ${nmos} ${width}
${prefix}4 vout1 vin1 vss vss ${nmos} ${mir}
.ends port_at_0487
