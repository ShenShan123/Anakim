* Analog Circuits SKY130, analogtobi_0232. See docs/source-audit.md.
.subckt gap_at_0232 vdd vin1 vout1 vss
C1 n5 vss 1p
C2 vout1 n5 1p
${prefix}3 n4 n5 vss vss ${nmos} ${width}
${prefix}4 vout1 vin1 n4 vss ${nmos} ${mir}
R5 vss n4 10k
R6 vout1 vdd 10k
.ends gap_at_0232
