* Analog Circuits SKY130, analogtobi_0046. See docs/source-audit.md.
.subckt port_at_0046 vdd vin1 vout1 vss
R1 vout1 vss 10k
R2 vin1 vout1 10k
${prefix}3 vdd vin1 vout1 vss ${nmos} ${width}
.ends port_at_0046
