* Analog Circuits SKY130, analogtobi_0202. See docs/source-audit.md.
.subckt gap_at_0202 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vin1 n5 vss ${nmos} ${width}
R3 n5 vss 10k
R4 vout1 n5 10k
.ends gap_at_0202
