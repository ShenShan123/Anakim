* Analog Circuits SKY130, analogtobi_0160. See docs/source-audit.md.
.subckt port_at_0160 vdd vin1 vout1 vss
R1 vdd n4 10k
R2 vin1 vout1 10k
${prefix}3 n4 vout1 vss vss ${nmos} ${width}
C4 n4 vout1 1p
.ends port_at_0160
