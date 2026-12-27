* Analog Circuits SKY130, analogtobi_1160. See docs/source-audit.md.
.subckt gap_at_1160 vb1 vb2 vb3 vcont1 vdd vout1 vout2 vss
L1 n13 wireL1 1u
RL1 wireL1 n12 1
L2 n9 wireL2 1u
RL2 wireL2 n8 1
L3 vdd wireL3 1u
RL3 wireL3 vout1 1
L4 vdd wireL4 1u
RL4 wireL4 vout2 1
C5 vout2 n13 1p
C6 vout1 n9 1p
R7 vb2 n15 10k
R8 n14 vb3 10k
R9 n11 vcont1 10k
R10 vb1 n10 10k
${prefix}11 n12 n8 vss n14 ${nmos} ${width}
${prefix}12 n8 n12 vss n15 ${nmos} ${mir}
${prefix}13 n11 n13 n11 vss ${nmos} ${mir}
${prefix}14 n11 n9 n11 vss ${nmos} ${mir}
${prefix}15 vout2 n10 n13 vss ${nmos} ${mir}
${prefix}16 vout1 n10 n9 vss ${nmos} ${mir}
.ends gap_at_1160
