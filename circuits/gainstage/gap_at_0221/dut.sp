* Analog Circuits SKY130, analogtobi_0221. See docs/source-audit.md.
.subckt gap_at_0221 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 n8 vss ${nmos} ${width}
${prefix}2 vout1 vin1 n7 vss ${nmos} ${mir}
${prefix}3 n8 vb1 vss vss ${nmos} ${mir}
${prefix}4 n7 vb1 vss vss ${nmos} ${mir}
R5 n7 n8 10k
R6 vout2 vdd 10k
R7 vout1 vdd 10k
.ends gap_at_0221
