* Analog Circuits SKY130, analogtobi_0830. See docs/source-audit.md.
.subckt port_at_0830 vdd vin1 vout1 vss
Q1 vout1 n5 vss external_npn
${prefix}2 vout1 vin1 n5 vss ${nmos} ${width}
R3 n5 vss 10k
R4 vdd vout1 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends port_at_0830
