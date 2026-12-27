* Analog Circuits SKY130, analogtobi_1130. See docs/source-audit.md.
.subckt port_at_1130 ib1 vcont1 vdd vout1 vout2 vss
${prefix}1 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout2 vdd vdd ${pmos} ${mir}
L3 n7 wireL3 1u
RL3 wireL3 vout2 1
L4 vout1 wireL4 1u
RL4 wireL4 n7 1
C5 vcont1 vout2 1p
C6 vcont1 vout1 1p
${prefix}7 ib1 ib1 vss vss ${nmos} ${width}
${prefix}8 n6 ib1 vss vss ${nmos} ${width}
${prefix}9 vout2 vout1 n6 vss ${nmos} ${width}
${prefix}10 vout1 vout2 n6 vss ${nmos} ${width}
.ends port_at_1130
