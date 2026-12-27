* Analog Circuits SKY130, analogtobi_1122. See docs/source-audit.md.
.subckt gap_at_1122 ib1 ib2 vcont1 vcont2 vdd vout1 vout2 vout3 vout4 vss
L1 vdd wireL1 1u
RL1 wireL1 vout3 1
L2 vout4 wireL2 1u
RL2 wireL2 vdd 1
L3 vout2 wireL3 1u
RL3 wireL3 vdd 1
L4 vdd wireL4 1u
RL4 wireL4 vout1 1
C5 n13 vss 1p
C6 vout4 n13 1p
C7 n12 vss 1p
C8 vout3 n12 1p
C9 vcont2 vout4 1p
C10 vcont2 vout3 1p
C11 n11 vss 1p
C12 vout2 n11 1p
C13 n10 vss 1p
C14 vout1 n10 1p
C15 vcont1 vout2 1p
C16 vcont1 vout1 1p
${prefix}17 n13 vout1 ib2 vss ${nmos} ${width}
${prefix}18 n12 vout2 ib2 vss ${nmos} ${mir}
${prefix}19 vout4 vout3 n13 vss ${nmos} ${mir}
${prefix}20 vout3 vout4 n12 vss ${nmos} ${mir}
${prefix}21 n11 vout4 ib1 vss ${nmos} ${mir}
${prefix}22 n10 vout3 ib1 vss ${nmos} ${mir}
${prefix}23 vout2 vout1 n11 vss ${nmos} ${mir}
${prefix}24 vout1 vout2 n10 vss ${nmos} ${mir}
.ends gap_at_1122
