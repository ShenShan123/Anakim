* Analog Circuits SKY130, analogtobi_0031. See docs/source-audit.md.
.subckt port_at_0031 vb1 vdd vin1 vout1 vss
R1 n5 vin1 10k
R2 vdd vout1 10k
${prefix}3 vout1 vb1 n5 vss ${nmos} ${width}
.ends port_at_0031
