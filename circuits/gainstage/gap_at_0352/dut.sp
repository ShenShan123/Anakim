* Analog Circuits SKY130, analogtobi_0352. See docs/source-audit.md.
.subckt gap_at_0352 ib1 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin2 ib1 vss ${nmos} ${width}
${prefix}2 vdd vin1 ib1 vss ${nmos} ${width}
${prefix}3 vdd n7 vout1 vss ${nmos} ${width}
R4 vout1 vss 10k
C5 n7 vss 1p
C6 vout1 vss 1p
${prefix}7 n7 vb1 vdd vdd ${pmos} ${mir}
.ends gap_at_0352
