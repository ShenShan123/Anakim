* Analog Circuits SKY130, analogtobi_0691. See docs/source-audit.md.
.subckt gap_at_0691 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 ib1 n6 vss vss ${nmos} ${width}
${prefix}2 vout1 vb1 ib1 vdd ${pmos} ${mir}
R3 vin1 n6 10k
R4 vout1 vss 10k
C5 vout1 vss 1p
.ends gap_at_0691
