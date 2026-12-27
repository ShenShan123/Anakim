* Analog Circuits SKY130, analogtobi_0243. See docs/source-audit.md.
.subckt port_at_0243 vdd vin1 vout1 vss
C1 n4 vss 1p
C2 vout1 n4 1p
R3 vin1 vss 10k
R4 vdd vout1 10k
${prefix}5 vout1 n4 vin1 vss ${nmos} ${width}
.ends port_at_0243
