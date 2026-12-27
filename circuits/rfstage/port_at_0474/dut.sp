* Analog Circuits SKY130, analogtobi_0474. See docs/source-audit.md.
.subckt port_at_0474 vdd vin1 vout1 vss
${prefix}1 n4 n6 n7 vss ${nmos} ${width}
${prefix}2 vout1 vdd n4 vss ${nmos} ${mir}
C3 vdd vout1 1p
L4 n5 wireL4 5n
RL4 wireL4 n6 1
L5 n7 wireL5 5n
RL5 wireL5 vss 1
L6 vdd wireL6 5n
RL6 wireL6 vout1 1
R7 vin1 n5 10k
R8 vdd vout1 10k
.ends port_at_0474
