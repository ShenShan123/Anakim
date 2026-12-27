* Analog Circuits SKY130, analogtobi_0883. See docs/source-audit.md.
.subckt gap_at_0883 ib1 vdd vin1 vout1 vss
Q1 n6 n11 n9 external_pnp
Q2 ib1 n11 n10 external_pnp
Q3 vout1 n7 vss external_npn
Q4 n6 n8 vin1 external_npn
Q5 vdd n6 vout1 external_npn
${prefix}6 n7 vin1 vout1 vout1 ${pmos} ${width}
${prefix}7 n8 n8 n6 n6 ${pmos} ${mir}
${prefix}8 vss ib1 n11 n11 ${pmos} ${mir}
R9 n8 vin1 10k
R10 vdd n9 10k
R11 vdd n10 10k
R12 vout1 vss 10k
R13 n7 vss 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0883
