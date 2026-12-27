* Analog Circuits SKY130, analogtobi_0476. See docs/source-audit.md.
.subckt port_at_0476 ib1 vdd vin1 vout1 vss
${prefix}1 n8 n6 n7 vss ${nmos} ${width}
${prefix}2 vout1 vdd n8 vss ${nmos} ${mir}
${prefix}3 ib1 ib1 vss vss ${nmos} ${mir}
C4 n9 n5 1p
C5 n7 vss 1p
C6 ib1 vss 1p
C7 vout1 vss 1p
L8 n5 wireL8 5n
RL8 wireL8 n7 1
L9 n7 wireL9 5n
RL9 wireL9 vss 1
L10 vdd wireL10 5n
RL10 wireL10 vout1 1
R11 n6 ib1 10k
R12 vdd vout1 10k
R13 vin1 n9 10k
.ends port_at_0476
