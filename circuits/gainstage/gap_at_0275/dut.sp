* Analog Circuits SKY130, analogtobi_0275. See docs/source-audit.md.
.subckt gap_at_0275 ib1 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}3 vdd n8 ib1 vss ${nmos} ${width}
${prefix}4 n7 vin1 ib1 vss ${nmos} ${width}
R5 vout1 vss 10k
R6 n8 vb2 10k
R7 n8 vout1 10k
.ends gap_at_0275
