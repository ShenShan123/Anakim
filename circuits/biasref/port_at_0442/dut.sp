* Analog Circuits SKY130, analogtobi_0442. See docs/source-audit.md.
.subckt port_at_0442 vdd vout1 vss
Q1 vss vss n9 external_pnp
Q2 vss vss n5 external_pnp
Q3 vss vss n6 external_pnp
R4 vout1 n9 10k
R5 n4 n5 10k
${prefix}6 n7 n7 n6 vss ${nmos} ${width}
${prefix}7 n8 n7 n4 vss ${nmos} ${width}
${prefix}8 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends port_at_0442
