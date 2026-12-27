* Analog Circuits SKY130, analogtobi_0375. See docs/source-audit.md.
.subckt gap_at_0375 vb1 vdd vout1 vss
${prefix}1 vout1 vb1 vdd vdd ${pmos} ${width}
${prefix}2 n5 vb1 vdd vdd ${pmos} ${mir}
Q3 vss n5 vout1 external_pnp
Q4 vss vss n5 external_pnp
.model external_pnp pnp is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0375
