* Analog Circuits SKY130, analogtobi_0491. See docs/source-audit.md.
.subckt port_at_0491 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 n5 vdd ${pmos} ${mir}
${prefix}2 n5 n6 vss vss ${nmos} ${width}
R3 n6 vin1 10k
L4 vout1 wireL4 5n
RL4 wireL4 vss 1
L5 vdd wireL5 5n
RL5 wireL5 n5 1
.ends port_at_0491
