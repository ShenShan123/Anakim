* Analog Circuits SKY130, analogtobi_0169. See docs/source-audit.md.
.subckt gap_at_0169 vb1 vdd vin1 vout1 vss
R1 vdd n5 10k
R2 vin1 n6 10k
R3 vdd vout1 10k
${prefix}4 n5 vb1 n6 vss ${nmos} ${width}
${prefix}5 vout1 n5 vss vss ${nmos} ${mir}
.ends gap_at_0169
