* Analog Circuits SKY130, analogtobi_1110. See docs/source-audit.md.
.subckt port_at_1110 ib1 vcont1 vdd vout1 vout2 vss
L1 vdd wireL1 1u
RL1 wireL1 n9 1
L2 vdd wireL2 1u
RL2 wireL2 n10 1
L3 vdd wireL3 1u
RL3 wireL3 n6 1
L4 vdd wireL4 1u
RL4 wireL4 n12 1
C5 n8 vss 1p
C6 n7 vss 1p
C7 vout2 n9 1p
C8 vout1 n12 1p
C9 n10 vcont1 1p
C10 n6 vcont1 1p
${prefix}11 ib1 n11 vss vss ${nmos} ${width}
${prefix}12 n8 n7 vss vss ${nmos} ${mir}
${prefix}13 n10 n6 n8 vss ${nmos} ${mir}
${prefix}14 n6 n10 n8 vss ${nmos} ${mir}
${prefix}15 n9 n10 vss vss ${nmos} ${mir}
${prefix}16 n12 n6 vss vss ${nmos} ${mir}
R17 n11 n7 10k
.ends port_at_1110
