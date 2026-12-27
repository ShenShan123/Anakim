* Analog Circuits SKY130, analogtobi_0948. See docs/source-audit.md.
.subckt gap_at_0948 vdd vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n12 n12 vdd ${pmos} ${mir}
${prefix}9 n10 n12 n13 vdd ${pmos} ${mir}
D10 n11 vss external_d
.model external_d D is=1e-14 n=1 rs=1
D11 n8 vss external_d
R12 vout1 vss 10k
R13 n6 vss 10k
R14 n10 n8 10k
${prefix}15 n9 n5 vss vss ${nmos} ${width}
Q16 n5 n6 vss external_npn
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0948
