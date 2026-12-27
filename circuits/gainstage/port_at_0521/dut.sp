* Analog Circuits SKY130, analogtobi_0521. See docs/source-audit.md.
.subckt port_at_0521 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}2 vout2 vin2 ib1 vss ${nmos} ${mir}
R3 vdd vout1 10k
R4 vdd vout2 10k
L5 vdd wireL5 1u
RL5 wireL5 vout1 1
L6 vdd wireL6 1u
RL6 wireL6 vout2 1
C7 vdd vout2 1p
C8 vdd vout1 1p
.ends port_at_0521
