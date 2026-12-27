* Analog Circuits SKY130, analogtobi_0134. See docs/source-audit.md.
.subckt gap_at_0134 ib1 vdd vin1 vout1 vss
${prefix}1 ib1 ib1 n5 vss ${nmos} ${width}
${prefix}2 vout1 ib1 n7 vss ${nmos} ${mir}
R3 n6 vin1 10k
R4 vdd vout1 10k
R5 n5 vss 10k
R6 n7 vss 10k
C7 n7 n6 1p
.ends gap_at_0134
