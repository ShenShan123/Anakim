* Analog Circuits SKY130, analogtobi_1085. See docs/source-audit.md.
.subckt port_at_1085 vb1 vdd vin1 vout1 vss
${prefix}1 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
R4 vdd n5 10k
R5 n6 vss 10k
${prefix}6 n5 n6 vss vss ${nmos} ${width}
${prefix}7 n7 n5 n6 vss ${nmos} ${width}
${prefix}8 n8 n6 vss vss ${nmos} ${width}
L9 n8 wireL9 5n
RL9 wireL9 vout1 1
L10 vin1 wireL10 5n
RL10 wireL10 n5 1
.ends port_at_1085
