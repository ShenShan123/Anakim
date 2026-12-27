* Analog Circuits SKY130, analogtobi_0946. See docs/source-audit.md.
.subckt gap_at_0946 vdd vout1 vss
Q1 n4 n4 vss external_npn
Q2 n8 n4 n5 external_npn
R3 vout1 n4 10k
R4 n5 vss 10k
${prefix}5 n8 n6 n9 vdd ${pmos} ${width}
${prefix}6 vout1 n6 n7 vdd ${pmos} ${mir}
${prefix}7 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n8 vdd vdd ${pmos} ${mir}
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0946
