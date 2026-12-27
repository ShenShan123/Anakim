* Analog Circuits SKY130, analogtobi_0264. See docs/source-audit.md.
.subckt gap_at_0264 vdd vin1 vout1 vss
${prefix}1 vout1 n5 vss vss ${nmos} ${width}
${prefix}2 n5 vin1 n4 vss ${nmos} ${mir}
R3 vdd vout1 10k
R4 n4 vout1 10k
R5 n4 vss 10k
R6 vdd n5 10k
.ends gap_at_0264
