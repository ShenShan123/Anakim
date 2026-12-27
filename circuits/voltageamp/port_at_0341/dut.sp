* Analog Circuits SKY130, analogtobi_0341. See docs/source-audit.md.
.subckt port_at_0341 vdd vin1 vout1 vss
C1 vout1 vss 1p
C2 n4 vout1 1p
C3 vdd n4 1p
R4 n4 vin1 10k
R5 vout1 vss 10k
${prefix}6 vout1 n4 vdd vdd ${pmos} ${width}
.ends port_at_0341
