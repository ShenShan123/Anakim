* Analog Circuits SKY130, analogtobi_1128. See docs/source-audit.md.
.subckt port_at_1128 vb2 vcont1 vdd vout1 vout2 vss
${prefix}1 vb2 vout2 vb2 vdd ${pmos} ${width}
${prefix}2 vb2 vout1 vb2 vdd ${pmos} ${mir}
${prefix}3 vout2 vout1 n8 n8 ${pmos} ${mir}
${prefix}4 vout1 vout2 n8 n8 ${pmos} ${mir}
${prefix}5 n8 vcont1 vdd vdd ${pmos} ${mir}
C6 n9 vss 1p
C7 n13 vss 1p
C8 vout2 n9 1p
C9 vout1 n13 1p
C10 vout1 vout2 1p
C11 n6 vss 1p
C12 n10 n6 1p
C13 vdd n8 1p
R14 vss n9 10k
R15 vss n13 10k
R16 vss n6 10k
R17 n11 vout2 10k
R18 vout1 n12 10k
L19 n7 wireL19 1u
RL19 wireL19 n10 1
L20 n7 wireL20 1u
RL20 wireL20 n11 1
L21 n12 wireL21 1u
RL21 wireL21 n7 1
.ends port_at_1128
