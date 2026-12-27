* Analog Circuits SKY130, analogtobi_0263. See docs/source-audit.md.
.subckt gap_at_0263 vdd vin1 vout1 vss
${prefix}1 vdd n4 vout1 vss ${nmos} ${width}
${prefix}2 n4 vin1 vout1 vss ${nmos} ${mir}
R3 vout1 vss 10k
R4 vdd n4 10k
.ends gap_at_0263
