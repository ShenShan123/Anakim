* Analog Circuits SKY130, analogtobi_0205. See docs/source-audit.md.
.subckt gap_at_0205 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n6 vin1 vss vss ${nmos} ${width}
${prefix}2 vout1 vb2 n6 vss ${nmos} ${width}
${prefix}3 n6 vb1 vdd vdd ${pmos} ${mir}
R4 vdd vout1 10k
.ends gap_at_0205
