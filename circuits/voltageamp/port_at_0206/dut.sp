* Analog Circuits SKY130, analogtobi_0206. See docs/source-audit.md.
.subckt port_at_0206 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 n5 vin1 vss ${nmos} ${width}
R2 vout1 vdd 10k
R3 n5 vb1 10k
.ends port_at_0206
