* Analog Circuits SKY130, analogtobi_0481. See docs/source-audit.md.
.subckt port_at_0481 vb1 vdd vin1 vout1 vss
L1 vin1 wireL1 5n
RL1 wireL1 n7 1
L2 n6 wireL2 5n
RL2 wireL2 vss 1
L3 vdd wireL3 5n
RL3 wireL3 vout1 1
${prefix}4 n5 n7 n6 vss ${nmos} ${width}
${prefix}5 vout1 vdd n5 vss ${nmos} ${width}
${prefix}6 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends port_at_0481
