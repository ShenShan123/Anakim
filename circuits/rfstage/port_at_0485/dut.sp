* Analog Circuits SKY130, analogtobi_0485. See docs/source-audit.md.
.subckt port_at_0485 ib1 vdd vin1 vin2 vout1 vout2 vss
L1 ib1 wireL1 5n
RL1 wireL1 n7 1
${prefix}2 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}3 vout2 vin2 ib1 vss ${nmos} ${mir}
R4 vdd vout1 10k
R5 vdd vout2 10k
C6 n7 vss 1p
.ends port_at_0485
