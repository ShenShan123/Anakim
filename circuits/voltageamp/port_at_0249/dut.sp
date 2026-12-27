* Analog Circuits SKY130, analogtobi_0249. See docs/source-audit.md.
.subckt port_at_0249 vdd vin1 vout1 vss
${prefix}1 vout1 n4 vss vss ${nmos} ${width}
R2 vin1 n4 10k
R3 vdd vout1 10k
R4 n4 vout1 10k
.ends port_at_0249
