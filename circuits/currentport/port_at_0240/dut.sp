* Analog Circuits SKY130, analogtobi_0240. See docs/source-audit.md.
.subckt port_at_0240 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 n5 vss vss ${nmos} ${width}
${prefix}2 n5 vb1 vin1 vss ${nmos} ${mir}
R3 n5 vdd 10k
.ends port_at_0240
