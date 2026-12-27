* Analog Circuits SKY130, analogtobi_1086. See docs/source-audit.md.
.subckt port_at_1086 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vdd n6 vss ${nmos} ${width}
${prefix}2 n6 vin1 vss vss ${nmos} ${mir}
${prefix}3 n5 vb1 vss vss ${nmos} ${mir}
${prefix}4 vdd vout1 n5 vss ${nmos} ${mir}
L5 vdd wireL5 5n
RL5 wireL5 vout1 1
R6 n5 vin1 10k
.ends port_at_1086
