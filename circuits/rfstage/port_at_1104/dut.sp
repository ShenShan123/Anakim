* Analog Circuits SKY130, analogtobi_1104. See docs/source-audit.md.
.subckt port_at_1104 vdd vin1 vout1 vss
${prefix}1 n6 n8 vss vss ${nmos} ${width}
${prefix}2 n7 n9 n6 vss ${nmos} ${mir}
${prefix}3 n4 n5 n7 vss ${nmos} ${mir}
R4 n8 vss 10k
R5 n9 n8 10k
R6 n5 n9 10k
R7 n4 n5 10k
C8 vout1 n4 1p
C9 n4 vin1 1p
C10 n8 n4 1p
C11 n9 vss 1p
C12 n5 vss 1p
L13 vdd wireL13 5n
RL13 wireL13 n4 1
.ends port_at_1104
