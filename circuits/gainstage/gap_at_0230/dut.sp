* Analog Circuits SKY130, analogtobi_0230. See docs/source-audit.md.
.subckt gap_at_0230 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vin1 vss ${nmos} ${width}
${prefix}2 vin1 n5 vss vss ${nmos} ${mir}
C3 n5 vout1 1p
C4 vss n5 1p
R5 vout1 vdd 10k
.ends gap_at_0230
