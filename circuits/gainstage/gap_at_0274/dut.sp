* Analog Circuits SKY130, analogtobi_0274. See docs/source-audit.md.
.subckt gap_at_0274 vb1 vdd vin1 vout1 vss
${prefix}1 n6 vin1 n5 vss ${nmos} ${width}
R2 vout1 vss 10k
R3 n5 vss 10k
R4 n5 vout1 10k
${prefix}5 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}6 n6 vb1 vdd vdd ${pmos} ${mir}
.ends gap_at_0274
