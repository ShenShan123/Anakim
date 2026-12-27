* Analog Circuits SKY130, analogtobi_1158. See docs/source-audit.md.
.subckt gap_at_1158 vb1 vb2 vb3 vcont1 vdd vout1 vout2 vss
L1 vdd wireL1 1u
RL1 wireL1 vout2 1
L2 vdd wireL2 1u
RL2 wireL2 vout1 1
C3 n10 vout2 1p
C4 n10 vout1 1p
C5 n9 vout2 1p
C6 n9 vout1 1p
R7 vb1 n8 10k
R8 vcont1 n9 10k
${prefix}9 vout2 vb3 vss vss ${nmos} ${width}
${prefix}10 vout1 vb2 vss vss ${nmos} ${mir}
${prefix}11 vout2 n8 vout2 vss ${nmos} ${mir}
${prefix}12 vout1 n8 vout1 vss ${nmos} ${mir}
.ends gap_at_1158
