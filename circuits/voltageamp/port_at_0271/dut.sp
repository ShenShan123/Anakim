* Analog Circuits SKY130, analogtobi_0271. See docs/source-audit.md.
.subckt port_at_0271 vdd vin1 vout1 vss
C1 n4 vout1 1p
C2 vin1 n4 1p
${prefix}3 vout1 n4 vss vss ${nmos} ${width}
R4 vdd vout1 10k
.ends port_at_0271
