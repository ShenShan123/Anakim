* Analog Circuits SKY130, analogtobi_0483. See docs/source-audit.md.
.subckt port_at_0483 vb1 vdd vin1 vout1 vss
L1 vdd wireL1 5n
RL1 wireL1 vout1 1
L2 vin1 wireL2 5n
RL2 wireL2 vss 1
L3 n7 wireL3 5n
RL3 wireL3 vss 1
L4 vdd wireL4 5n
RL4 wireL4 n8 1
${prefix}5 vout1 vdd n6 vss ${nmos} ${width}
${prefix}6 n6 vb1 vin1 vss ${nmos} ${mir}
${prefix}7 n5 vb1 n7 vss ${nmos} ${mir}
${prefix}8 n8 vdd n5 vss ${nmos} ${mir}
.ends port_at_0483
