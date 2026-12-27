* Analog Circuits SKY130, analogtobi_1115. See docs/source-audit.md.
.subckt port_at_1115 vcont1 vdd vout1 vout2 vss
${prefix}1 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}2 n5 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n5 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 n8 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n5 vss vss ${nmos} ${width}
${prefix}6 n5 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n5 vss vss ${nmos} ${width}
${prefix}8 vout2 n8 vss vss ${nmos} ${width}
L9 n5 wireL9 1u
RL9 wireL9 n8 1
C10 n8 n7 1p
C11 n7 vcont1 1p
C12 n6 vcont1 1p
C13 n5 n6 1p
R14 n7 vss 10k
R15 n6 vss 10k
.ends port_at_1115
