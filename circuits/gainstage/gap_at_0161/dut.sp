* Analog Circuits SKY130, analogtobi_0161. See docs/source-audit.md.
.subckt gap_at_0161 vdd vin1 vout1 vss
${prefix}1 n4 vout1 vss vss ${nmos} ${width}
${prefix}2 vdd n4 vout1 vss ${nmos} ${mir}
R3 vout1 vss 10k
R4 vin1 n4 10k
C5 vout1 vss 1p
.ends gap_at_0161
