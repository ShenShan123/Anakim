* Analog Circuits SKY130, analogtobi_0342. See docs/source-audit.md.
.subckt port_at_0342 vdd vin1 vout1 vss
R1 n5 n4 10k
R2 vout1 vss 10k
R3 n4 vin1 10k
C4 vout1 n5 1p
C5 vdd n4 1p
C6 vout1 vss 1p
${prefix}7 vout1 n4 vdd vdd ${pmos} ${width}
.ends port_at_0342
