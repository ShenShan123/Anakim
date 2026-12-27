* Analog Circuits SKY130, analogtobi_0209. See docs/source-audit.md.
.subckt port_at_0209 vdd vin1 vout1 vss
${prefix}1 vout1 n4 vin1 vss ${nmos} ${width}
R2 vss n4 10k
R3 n4 vout1 10k
R4 vout1 vdd 10k
.ends port_at_0209
