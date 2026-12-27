* Analog Circuits SKY130, analogtobi_0127. See docs/source-audit.md.
.subckt gap_at_0127 vdd vin1 vout1 vss
${prefix}1 vout1 n4 vss vss ${nmos} ${width}
${prefix}2 n4 vin1 vss vss ${nmos} ${mir}
R3 vdd vout1 10k
R4 vdd n4 10k
.ends gap_at_0127
