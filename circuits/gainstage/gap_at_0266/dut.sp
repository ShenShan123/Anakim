* Analog Circuits SKY130, analogtobi_0266. See docs/source-audit.md.
.subckt gap_at_0266 vdd vin1 vout1 vss
${prefix}1 vout1 n6 n5 vss ${nmos} ${width}
${prefix}2 n6 n4 vss vss ${nmos} ${mir}
R3 n5 vss 10k
R4 vin1 n4 10k
R5 n4 n5 10k
R6 vdd vout1 10k
R7 vdd n6 10k
.ends gap_at_0266
