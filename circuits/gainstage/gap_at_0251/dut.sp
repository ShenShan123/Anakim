* Analog Circuits SKY130, analogtobi_0251. See docs/source-audit.md.
.subckt gap_at_0251 vdd vin1 vout1 vss
R1 vout1 vss 10k
R2 n4 vss 10k
R3 n4 vout1 10k
R4 vdd n5 10k
${prefix}5 n5 vin1 n4 vss ${nmos} ${width}
${prefix}6 vout1 n5 vdd vdd ${pmos} ${mir}
.ends gap_at_0251
