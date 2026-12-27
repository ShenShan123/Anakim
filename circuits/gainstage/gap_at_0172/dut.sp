* Analog Circuits SKY130, analogtobi_0172. See docs/source-audit.md.
.subckt gap_at_0172 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 ib1 vb1 vout1 vdd ${pmos} ${mir}
${prefix}2 vout1 ib1 vss vss ${nmos} ${width}
R3 vdd vout1 10k
R4 vin1 ib1 10k
.ends gap_at_0172
