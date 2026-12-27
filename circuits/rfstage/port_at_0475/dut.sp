* Analog Circuits SKY130, analogtobi_0475. See docs/source-audit.md.
.subckt port_at_0475 ib1 vdd vin1 vout1 vss
C1 vss n8 1p
C2 vin1 n5 1p
C3 ib1 vss 1p
C4 vdd vout1 1p
L5 n5 wireL5 5n
RL5 wireL5 n8 1
L6 vdd wireL6 5n
RL6 wireL6 vout1 1
L7 n7 wireL7 5n
RL7 wireL7 vss 1
${prefix}8 ib1 ib1 vss vss ${nmos} ${width}
${prefix}9 vout1 vdd n6 vss ${nmos} ${mir}
${prefix}10 n6 n8 n7 vss ${nmos} ${mir}
R11 n8 ib1 10k
R12 vdd vout1 10k
.ends port_at_0475
