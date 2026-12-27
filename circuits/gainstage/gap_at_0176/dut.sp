* Analog Circuits SKY130, analogtobi_0176. See docs/source-audit.md.
.subckt gap_at_0176 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 ib1 vss ${nmos} ${width}
${prefix}2 vdd vout1 ib1 vss ${nmos} ${mir}
R3 vdd vout1 10k
R4 vin1 ib1 10k
.ends gap_at_0176
