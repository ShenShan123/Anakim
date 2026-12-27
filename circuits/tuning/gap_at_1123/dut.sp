* Analog Circuits SKY130, analogtobi_1123. See docs/source-audit.md.
.subckt gap_at_1123 ib1 ib2 vcont1 vcont2 vdd vout1 vout2 vout3 vout4 vss
L1 vdd wireL1 1u
RL1 wireL1 vout1 1
L2 vdd wireL2 1u
RL2 wireL2 vout3 1
L3 vout4 wireL3 1u
RL3 wireL3 vdd 1
L4 vout2 wireL4 1u
RL4 wireL4 vdd 1
C5 vcont2 vout4 1p
C6 vcont2 vout3 1p
C7 vcont1 vout2 1p
C8 vcont1 vout1 1p
${prefix}9 vout4 vout1 ib2 vss ${nmos} ${width}
${prefix}10 vout3 vout2 ib2 vss ${nmos} ${mir}
${prefix}11 vout2 vout4 ib1 vss ${nmos} ${mir}
${prefix}12 vout1 vout3 ib1 vss ${nmos} ${mir}
${prefix}13 vout4 vout3 ib2 vss ${nmos} ${mir}
${prefix}14 vout3 vout4 ib2 vss ${nmos} ${mir}
${prefix}15 vout2 vout1 ib1 vss ${nmos} ${mir}
${prefix}16 vout1 vout2 ib1 vss ${nmos} ${mir}
.ends gap_at_1123
