* Analog Circuits SKY130, analogtobi_0482. See docs/source-audit.md.
.subckt port_at_0482 vb1 vdd vin1 vout1 vss
${prefix}1 vdd vb1 n5 vss ${nmos} ${width}
${prefix}2 vout1 vdd n5 vss ${nmos} ${mir}
${prefix}3 n5 n6 n7 vss ${nmos} ${mir}
L4 vdd wireL4 5n
RL4 wireL4 vout1 1
L5 n7 wireL5 5n
RL5 wireL5 vss 1
L6 vin1 wireL6 5n
RL6 wireL6 n6 1
.ends port_at_0482
