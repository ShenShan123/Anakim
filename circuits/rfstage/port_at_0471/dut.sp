* Analog Circuits SKY130, analogtobi_0471. See docs/source-audit.md.
.subckt port_at_0471 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n6 vb1 n7 vss ${nmos} ${width}
${prefix}2 vout1 vb2 n6 vss ${nmos} ${mir}
C3 vdd vout1 1p
L4 vdd wireL4 5n
RL4 wireL4 vout1 1
R5 vdd vout1 10k
R6 vin1 n7 10k
.ends port_at_0471
