* Analog Circuits SKY130, analogtobi_1171. See docs/source-audit.md.
.subckt gap_at_1171 ib1 vcont1 vdd vout1 vout2 vss
L1 n8 wireL1 1u
RL1 wireL1 vdd 1
L2 n6 wireL2 1u
RL2 wireL2 vdd 1
${prefix}3 vout2 vdd n13 vss ${nmos} ${width}
${prefix}4 vout1 vdd n14 vss ${nmos} ${mir}
${prefix}5 n13 n9 n11 vss ${nmos} ${mir}
${prefix}6 n14 n10 n11 vss ${nmos} ${mir}
${prefix}7 n11 ib1 vss vss ${nmos} ${mir}
${prefix}8 vdd n6 n10 vss ${nmos} ${mir}
${prefix}9 n10 ib1 vss vss ${nmos} ${mir}
${prefix}10 vdd n12 n9 vss ${nmos} ${mir}
${prefix}11 n9 ib1 vss vss ${nmos} ${mir}
${prefix}12 ib1 ib1 vss vss ${nmos} ${mir}
${prefix}13 n7 ib1 vss vss ${nmos} ${mir}
${prefix}14 n8 n6 n7 vss ${nmos} ${mir}
${prefix}15 n6 n12 n7 vss ${nmos} ${mir}
C16 vcont1 n8 1p
C17 vcont1 n6 1p
R18 vdd vout2 10k
R19 vdd vout1 10k
.ends gap_at_1171
