* Analog Circuits SKY130, analogtobi_0832. See docs/source-audit.md.
.subckt gap_at_0832 vdd vin1 vout1 vss
Q1 vdd n8 vout1 external_npn
Q2 n8 n6 n7 external_npn
Q3 n6 n6 n5 external_npn
${prefix}4 n7 vin1 vss vss ${nmos} ${width}
${prefix}5 n5 n5 vss vss ${nmos} ${mir}
R6 vin1 vout1 10k
R7 vout1 vss 10k
R8 vdd n7 10k
R9 vdd n6 10k
R10 vdd n8 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends gap_at_0832
