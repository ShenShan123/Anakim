* Analog Circuits SKY130, analogtobi_0067. See docs/source-audit.md.
.subckt gap_at_0067 vdd vin1 vout1 vss
${prefix}1 n4 vout1 vdd vdd ${pmos} ${mir}
${prefix}2 vdd n4 vout1 vss ${nmos} ${width}
${prefix}3 n4 vin1 vss vss ${nmos} ${width}
R4 vout1 vss 10k
.ends gap_at_0067
