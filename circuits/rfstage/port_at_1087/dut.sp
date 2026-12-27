* Analog Circuits SKY130, analogtobi_1087. See docs/source-audit.md.
.subckt port_at_1087 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n6 vin2 vss ${nmos} ${width}
${prefix}2 vout2 n7 vin1 vss ${nmos} ${mir}
R3 vdd vout1 10k
R4 vdd vout2 10k
L5 vin2 wireL5 5n
RL5 wireL5 vss 1
L6 vin1 wireL6 5n
RL6 wireL6 vss 1
C7 n7 vin2 1p
C8 n6 vin1 1p
.ends port_at_1087
