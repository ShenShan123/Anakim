* Analog Circuits SKY130, analogtobi_0484. See docs/source-audit.md.
.subckt port_at_0484 vdd vin1 vin2 vout1 vss
L1 vdd wireL1 5n
RL1 wireL1 n9 1
L2 n8 wireL2 5n
RL2 wireL2 vss 1
L3 vdd wireL3 5n
RL3 wireL3 vout1 1
L4 n6 wireL4 5n
RL4 wireL4 vss 1
${prefix}5 n7 vin2 n8 vss ${nmos} ${width}
${prefix}6 vout1 vdd n5 vss ${nmos} ${mir}
${prefix}7 n5 vin1 n6 vss ${nmos} ${mir}
${prefix}8 n9 vdd n7 vss ${nmos} ${mir}
.ends port_at_0484
