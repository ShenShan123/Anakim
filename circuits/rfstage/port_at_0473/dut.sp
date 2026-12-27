* Analog Circuits SKY130, analogtobi_0473. See docs/source-audit.md.
.subckt port_at_0473 ib1 vdd vin1 vout1 vss
L1 vdd wireL1 5n
RL1 wireL1 vout1 1
L2 n6 wireL2 5n
RL2 wireL2 vss 1
C3 vout1 vss 1p
C4 n6 vss 1p
C5 ib1 vss 1p
R6 vdd vout1 10k
R7 vin1 n6 10k
${prefix}8 ib1 ib1 vss vss ${nmos} ${width}
${prefix}9 vout1 vdd n5 vss ${nmos} ${mir}
${prefix}10 n5 ib1 n6 vss ${nmos} ${mir}
.ends port_at_0473
