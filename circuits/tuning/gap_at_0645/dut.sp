* Analog Circuits SKY130, analogtobi_0645. See docs/source-audit.md.
.subckt gap_at_0645 vcont1 vdd vout1 vss
${prefix}1 n6 vcont1 vss vss ${nmos} ${width}
${prefix}2 n7 n6 vss vss ${nmos} ${width}
${prefix}3 vout1 n7 vss vss ${nmos} ${width}
${prefix}4 n6 vcont1 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n7 vdd vdd ${pmos} ${mir}
R7 n6 n4 10k
R8 n6 vcont1 10k
C9 vcont1 n5 1p
C10 vcont1 n6 1p
C11 vcont1 vss 1p
C12 n6 vss 1p
L13 n5 wireL13 1u
RL13 wireL13 n4 1
.ends gap_at_0645
