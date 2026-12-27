* Analog Circuits SKY130, analogtobi_1118. See docs/source-audit.md.
.subckt port_at_1118 ib1 vcont1 vdd vout1 vout2 vss
L1 vdd wireL1 1u
RL1 wireL1 vout1 1
L2 vout2 wireL2 1u
RL2 wireL2 vdd 1
${prefix}3 ib1 ib1 n7 n7 ${nmos} ${width}
${prefix}4 n6 ib1 vss vss ${nmos} ${mir}
${prefix}5 vout2 vout1 n6 vss ${nmos} ${mir}
${prefix}6 vout1 vout2 n6 vss ${nmos} ${mir}
${prefix}7 vcont1 vout1 vcont1 vss ${nmos} ${mir}
${prefix}8 vcont1 vout2 vcont1 vss ${nmos} ${mir}
C9 n6 n7 1p
.ends port_at_1118
