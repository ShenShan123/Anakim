* Analog Circuits SKY130, analogtobi_0217. See docs/source-audit.md.
.subckt port_at_0217 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n4 vss ${nmos} ${width}
R2 vout1 vdd 10k
R3 vss n4 10k
.ends port_at_0217
