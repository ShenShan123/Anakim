* Analog Circuits SKY130, analogtobi_0592. See docs/source-audit.md.
.subckt port_at_0592 vcont1 vdd vin1 vin2 vout1 vout2 vss
C1 vout1 vout2 1p
L2 n9 wireL2 5n
RL2 wireL2 vout2 1
L3 n7 wireL3 5n
RL3 wireL3 vout1 1
L4 n8 wireL4 5n
RL4 wireL4 n9 1
L5 n8 wireL5 5n
RL5 wireL5 n7 1
${prefix}6 n9 n7 vss vss ${nmos} ${width}
${prefix}7 n9 vin2 vss vss ${nmos} ${width}
${prefix}8 n7 n9 vss vss ${nmos} ${width}
${prefix}9 n7 vin1 vss vss ${nmos} ${width}
${prefix}10 n8 vcont1 vdd vdd ${pmos} ${mir}
.ends port_at_0592
