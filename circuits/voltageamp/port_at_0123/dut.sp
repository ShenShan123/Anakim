* Analog Circuits SKY130, analogtobi_0123. See docs/source-audit.md.
.subckt port_at_0123 vb1 vdd vin1 vout1 vss
R1 n5 vb1 10k
R2 vdd vout1 10k
${prefix}3 vout1 n5 vss vss ${nmos} ${width}
C4 n5 vin1 1p
.ends port_at_0123
