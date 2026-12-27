* Analog Circuits SKY130, analogtobi_0254. See docs/source-audit.md.
.subckt gap_at_0254 vdd vin1 vout1 vss
${prefix}1 vout1 n6 vss vss ${nmos} ${width}
${prefix}2 n6 n5 vss vss ${nmos} ${mir}
${prefix}3 n5 n4 vss vss ${nmos} ${mir}
R4 n4 vout1 10k
R5 vin1 n4 10k
R6 vdd vout1 10k
R7 vdd n6 10k
R8 vdd n5 10k
.ends gap_at_0254
