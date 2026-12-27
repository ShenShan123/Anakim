* Analog Circuits SKY130, analogtobi_0245. See docs/source-audit.md.
.subckt port_at_0245 vb1 vdd vin1 vout1 vss
C1 n5 vss 1p
C2 vout1 n5 1p
${prefix}3 vin1 n5 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vin1 vss ${nmos} ${mir}
R5 vdd vout1 10k
.ends port_at_0245
