* Analog Circuits SKY130, analogtobi_0591. See docs/source-audit.md.
.subckt port_at_0591 vdd vin1 vin2 vout1 vout2 vss
L1 n8 wireL1 5n
RL1 wireL1 vout2 1
L2 n6 wireL2 5n
RL2 wireL2 vout1 1
L3 vdd wireL3 5n
RL3 wireL3 n7 1
L4 vdd wireL4 5n
RL4 wireL4 n9 1
L5 vdd wireL5 5n
RL5 wireL5 n8 1
L6 vdd wireL6 5n
RL6 wireL6 n6 1
${prefix}7 n7 n9 vss vss ${nmos} ${width}
${prefix}8 n7 vin2 vss vss ${nmos} ${mir}
${prefix}9 n9 n7 vss vss ${nmos} ${mir}
${prefix}10 n9 vin1 vss vss ${nmos} ${mir}
${prefix}11 n8 n6 vss vss ${nmos} ${mir}
${prefix}12 n8 n7 vin2 vss ${nmos} ${mir}
${prefix}13 n6 n8 vss vss ${nmos} ${mir}
${prefix}14 n6 n9 vss vss ${nmos} ${mir}
C15 vout1 vout2 1p
.ends port_at_0591
