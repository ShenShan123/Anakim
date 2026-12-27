* Analog Circuits SKY130, analogtobi_0273. See docs/source-audit.md.
.subckt port_at_0273 vdd vin1 vout1 vss
C1 n4 vss 1p
C2 vout1 n4 1p
${prefix}3 vout1 n4 vin1 vss ${nmos} ${width}
R4 vdd vout1 10k
.ends port_at_0273
