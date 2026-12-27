* Analog Circuits SKY130, analogtobi_1109. See docs/source-audit.md.
.subckt port_at_1109 ib1 vcont1 vdd vout1 vout2 vss
${prefix}1 n10 n11 vdd vdd ${pmos} ${width}
${prefix}2 n12 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n11 n7 n9 vdd ${pmos} ${mir}
${prefix}4 n7 n11 n9 vdd ${pmos} ${mir}
${prefix}5 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}6 ib1 ib1 vdd vdd ${pmos} ${mir}
R7 ib1 n8 10k
C8 vout2 n10 1p
C9 vout1 n12 1p
C10 n9 vss 1p
C11 n8 vss 1p
D12 n11 vcont1 external_d
.model external_d D is=1e-14 n=1 rs=1
D13 n7 vcont1 external_d
L14 n12 wireL14 1u
RL14 wireL14 vss 1
L15 n10 wireL15 1u
RL15 wireL15 vss 1
L16 n11 wireL16 1u
RL16 wireL16 vss 1
L17 n7 wireL17 1u
RL17 wireL17 vss 1
.ends port_at_1109
