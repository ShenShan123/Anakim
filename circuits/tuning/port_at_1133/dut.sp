* Analog Circuits SKY130, analogtobi_1133. See docs/source-audit.md.
.subckt port_at_1133 vcont1 vdd vout1 vout2 vout3 vout4 vss
L1 vdd wireL1 1u
RL1 wireL1 vout2 1
L2 vout1 wireL2 1u
RL2 wireL2 vdd 1
L3 vout3 wireL3 1u
RL3 wireL3 vdd 1
L4 vdd wireL4 1u
RL4 wireL4 vout4 1
C5 vout2 vss 1p
C6 vout1 vss 1p
C7 vout4 vss 1p
C8 vout3 vss 1p
${prefix}9 n9 vout1 n7 vss ${nmos} ${width}
${prefix}10 vout1 vout4 n11 vss ${nmos} ${mir}
${prefix}11 vout2 vout3 n9 vss ${nmos} ${mir}
${prefix}12 n11 vout2 n7 vss ${nmos} ${mir}
${prefix}13 vout4 vout2 n8 vss ${nmos} ${mir}
${prefix}14 vout3 vout1 n10 vss ${nmos} ${mir}
${prefix}15 n7 vcont1 vss vss ${nmos} ${mir}
${prefix}16 n8 vout3 n7 vss ${nmos} ${mir}
${prefix}17 n10 vout4 n7 vss ${nmos} ${mir}
.ends port_at_1133
