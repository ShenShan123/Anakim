* Analog Circuits SKY130, analogtobi_0694. See docs/source-audit.md.
.subckt port_at_0694 vdd vin1 vout1 vss
C1 n4 vss 1p
R2 vdd vout1 10k
R3 n4 vss 10k
${prefix}4 vout1 vin1 n4 vss ${nmos} ${width}
.ends port_at_0694
