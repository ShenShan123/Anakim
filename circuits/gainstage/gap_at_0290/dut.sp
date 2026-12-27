* Analog Circuits SKY130, analogtobi_0290. See docs/source-audit.md.
.subckt gap_at_0290 vb1 vdd vin1 vout1 vss
R1 vout1 vss 10k
${prefix}2 n5 vin1 vdd vdd ${pmos} ${width}
${prefix}3 vout1 vb1 n5 vdd ${pmos} ${mir}
.ends gap_at_0290
