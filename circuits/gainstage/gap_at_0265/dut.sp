* Analog Circuits SKY130, analogtobi_0265. See docs/source-audit.md.
.subckt gap_at_0265 vdd vin1 vout1 vss
${prefix}1 vdd n5 vout1 vss ${nmos} ${width}
${prefix}2 n5 n4 vss vss ${nmos} ${mir}
R3 vout1 vss 10k
R4 vin1 n4 10k
R5 n4 vout1 10k
R6 vdd n5 10k
.ends gap_at_0265
