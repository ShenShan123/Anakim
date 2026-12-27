* Analog Circuits SKY130, analogtobi_1024. See docs/source-audit.md.
.subckt port_at_1024 vdd vout1 vout2 vss
${prefix}1 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n5 vss vss ${nmos} ${width}
Q8 n6 n7 n8 external_npn
Q9 n5 n7 vss external_npn
R10 vout2 vss 10k
R11 vout1 vss 10k
R12 n8 vss 10k
R13 n7 vss 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends port_at_1024
