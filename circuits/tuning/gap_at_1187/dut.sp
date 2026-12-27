* Analog Circuits SKY130, analogtobi_1187. See docs/source-audit.md.
.subckt gap_at_1187 vb1 vcont1 vdd vout1 vout2 vss
Q1 vout2 n12 n13 external_npn
Q2 vout1 n8 n7 external_npn
L3 vdd wireL3 1u
RL3 wireL3 vout2 1
L4 n12 wireL4 1u
RL4 wireL4 vb1 1
L5 n13 wireL5 1u
RL5 wireL5 n10 1
L6 vb1 wireL6 1u
RL6 wireL6 n8 1
L7 n10 wireL7 1u
RL7 wireL7 n7 1
L8 vdd wireL8 1u
RL8 wireL8 vout1 1
C9 n11 n13 1p
C10 n9 n7 1p
C11 n12 n13 1p
C12 n8 n7 1p
R13 n11 vss 10k
R14 n9 vss 10k
R15 n10 vss 10k
${prefix}16 vcont1 n11 vcont1 vss ${nmos} ${width}
${prefix}17 vcont1 n9 vcont1 vss ${nmos} ${mir}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_1187
