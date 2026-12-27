* Analog Circuits SKY130, analogtobi_0235. See docs/source-audit.md.
.subckt port_at_0235 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
R2 vout1 vdd 10k
.ends port_at_0235
