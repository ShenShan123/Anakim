* Analog Circuits SKY130, analogtobi_1165. See docs/source-audit.md.
.subckt port_at_1165 vcont1 vdd vin1 vin2 vout1 vout2 vss
L1 n7 wireL1 1u
RL1 wireL1 vss 1
L2 n8 wireL2 1u
RL2 wireL2 vss 1
L3 vdd wireL3 1u
RL3 wireL3 vout2 1
L4 vdd wireL4 1u
RL4 wireL4 vout1 1
${prefix}5 vout2 vdd vin2 vss ${nmos} ${width}
${prefix}6 vout1 vdd vin1 vss ${nmos} ${mir}
${prefix}7 vout2 vout1 n7 vss ${nmos} ${mir}
${prefix}8 vout1 vout2 n8 vss ${nmos} ${mir}
C9 n7 vcont1 1p
C10 n8 vcont1 1p
C11 vout2 n7 1p
C12 vout1 n8 1p
.ends port_at_1165
