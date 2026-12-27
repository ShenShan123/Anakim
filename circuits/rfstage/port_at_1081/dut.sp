* Analog Circuits SKY130, analogtobi_1081. See docs/source-audit.md.
.subckt port_at_1081 vb1 vdd vin1 vout1 vss
${prefix}1 n7 n8 n6 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n7 vss ${nmos} ${mir}
L3 vin1 wireL3 5n
RL3 wireL3 n8 1
L4 n5 wireL4 5n
RL4 wireL4 vss 1
L5 n6 wireL5 5n
RL5 wireL5 n5 1
L6 vdd wireL6 5n
RL6 wireL6 vb1 1
L7 vb1 wireL7 5n
RL7 wireL7 vout1 1
C8 n8 n5 1p
.ends port_at_1081
