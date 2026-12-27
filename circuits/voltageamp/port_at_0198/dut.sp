* Analog Circuits SKY130, analogtobi_0198. See docs/source-audit.md.
.subckt port_at_0198 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n4 vss ${nmos} ${width}
R2 vout1 n4 10k
R3 n4 vss 10k
R4 vdd vout1 10k
.ends port_at_0198
