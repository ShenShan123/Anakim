* Analog Circuits SKY130, analogtobi_0280. See docs/source-audit.md.
.subckt gap_at_0280 vb1 vdd vin1 vout1 vss
R1 n6 vout1 10k
R2 n5 n6 10k
R3 vin1 n5 10k
C4 n6 vss 1p
${prefix}5 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n5 vss vss ${nmos} ${width}
.ends gap_at_0280
