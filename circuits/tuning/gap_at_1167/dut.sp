* Analog Circuits SKY130, analogtobi_1167. See docs/source-audit.md.
.subckt gap_at_1167 vb1 vb2 vcont1 vcont2 vdd vout1 vout2 vss
${prefix}1 n14 n19 vss n21 ${nmos} ${width}
${prefix}2 n8 n9 vss n15 ${nmos} ${mir}
${prefix}3 n12 n22 n10 n23 ${nmos} ${mir}
${prefix}4 n13 n24 n11 n25 ${nmos} ${mir}
${prefix}5 n18 n16 vss n20 ${nmos} ${mir}
${prefix}6 n16 n18 vss n17 ${nmos} ${mir}
L7 vdd wireL7 1u
RL7 wireL7 n14 1
L8 vdd wireL8 1u
RL8 wireL8 n8 1
L9 n19 wireL9 1u
RL9 wireL9 n18 1
L10 n9 wireL10 1u
RL10 wireL10 n16 1
L11 vdd wireL11 1u
RL11 wireL11 n19 1
L12 vdd wireL12 1u
RL12 wireL12 n9 1
R13 n21 vss 10k
R14 n15 vss 10k
R15 n20 vss 10k
R16 n17 vss 10k
R17 n12 vss 10k
R18 n10 vss 10k
R19 n22 vb2 10k
R20 vss n23 10k
R21 n13 vss 10k
R22 n11 vss 10k
R23 n24 vb1 10k
R24 vss n25 10k
C25 vdd vss 1p
C26 vout2 n14 1p
C27 vdd vss 1p
C28 vout1 n8 1p
C29 n12 n19 1p
C30 n10 n9 1p
C31 vdd vss 1p
C32 n13 n19 1p
C33 n13 n19 1p
C34 n11 n9 1p
C35 n11 n9 1p
C36 vcont2 vss 1p
C37 vcont2 n18 1p
C38 vcont1 vss 1p
C39 vcont1 n16 1p
.ends gap_at_1167
