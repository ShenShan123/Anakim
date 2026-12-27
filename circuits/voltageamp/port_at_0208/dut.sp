* Analog Circuits SKY130, analogtobi_0208. See docs/source-audit.md.
.subckt port_at_0208 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
R2 vin1 vout1 10k
R3 vout1 vdd 10k
.ends port_at_0208
