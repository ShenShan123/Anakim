* Analog Circuits SKY130, analogtobi_1113. See docs/source-audit.md.
.subckt port_at_1113 vb2 vcont1 vdd vout1 vout2 vss
${prefix}1 n6 vcont1 vdd vdd ${pmos} ${mir}
L2 vdd wireL2 1u
RL2 wireL2 n8 1
L3 vdd wireL3 1u
RL3 wireL3 n7 1
L4 vdd wireL4 1u
RL4 wireL4 n12 1
L5 vdd wireL5 1u
RL5 wireL5 n11 1
L6 n6 wireL6 1u
RL6 wireL6 n10 1
L7 n6 wireL7 1u
RL7 wireL7 n9 1
C8 vout2 n8 1p
C9 vout1 n11 1p
C10 vb2 n10 1p
C11 vb2 n9 1p
${prefix}12 n8 n7 vss vss ${nmos} ${width}
${prefix}13 n11 n12 vss vss ${nmos} ${width}
${prefix}14 n7 n10 vss vss ${nmos} ${width}
${prefix}15 n12 n9 vss vss ${nmos} ${width}
${prefix}16 n10 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n10 vss vss ${nmos} ${width}
.ends port_at_1113
