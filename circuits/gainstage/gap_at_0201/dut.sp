* Analog Circuits SKY130, analogtobi_0201. See docs/source-audit.md.
.subckt gap_at_0201 vb1 vdd vin1 vout1 vss
${prefix}1 n5 vin1 vss vss ${nmos} ${width}
${prefix}2 vout1 vb1 n5 vdd ${pmos} ${mir}
R3 vout1 vss 10k
R4 vdd n5 10k
.ends gap_at_0201
