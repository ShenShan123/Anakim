* Analog Circuits SKY130, analogtobi_1132. See docs/source-audit.md.
.subckt port_at_1132 vcont1 vdd vout1 vout2 vout3 vout4 vss
L1 vout1 wireL1 1u
RL1 wireL1 vdd 1
L2 vdd wireL2 1u
RL2 wireL2 vout2 1
L3 vdd wireL3 1u
RL3 wireL3 vout3 1
L4 vout4 wireL4 1u
RL4 wireL4 vdd 1
C5 vout2 vss 1p
C6 vout1 vss 1p
C7 vout3 vss 1p
C8 vout4 vss 1p
${prefix}9 n7 vcont1 vss vss ${nmos} ${width}
${prefix}10 vout2 vout4 n7 vss ${nmos} ${mir}
${prefix}11 vout2 vout1 n7 vss ${nmos} ${mir}
${prefix}12 vout1 vout3 n7 vss ${nmos} ${mir}
${prefix}13 vout1 vout2 n7 vss ${nmos} ${mir}
${prefix}14 vout3 vout2 n7 vss ${nmos} ${mir}
${prefix}15 vout3 vout4 n7 vss ${nmos} ${mir}
${prefix}16 vout4 vout1 n7 vss ${nmos} ${mir}
${prefix}17 vout4 vout3 n7 vss ${nmos} ${mir}
.ends port_at_1132
