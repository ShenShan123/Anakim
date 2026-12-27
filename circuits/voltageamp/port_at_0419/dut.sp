* Analog Circuits SKY130, analogtobi_0419. See docs/source-audit.md.
.subckt port_at_0419 ib1 vdd vin1 vout1 vss
R1 vdd vout1 10k
${prefix}2 vout1 vin1 ib1 vss ${nmos} ${width}
C3 vdd vout1 1p
C4 vout1 ib1 1p
L5 vdd wireL5 1u
RL5 wireL5 vout1 1
.ends port_at_0419
