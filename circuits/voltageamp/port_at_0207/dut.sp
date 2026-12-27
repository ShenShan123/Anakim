* Analog Circuits SKY130, analogtobi_0207. See docs/source-audit.md.
.subckt port_at_0207 vb1 vdd vin1 vout1 vss
R1 vin1 vout1 10k
R2 vout1 vdd 10k
${prefix}3 vout1 vb1 vin1 vss ${nmos} ${width}
.ends port_at_0207
