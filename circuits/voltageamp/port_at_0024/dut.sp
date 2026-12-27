* Analog Circuits SKY130, analogtobi_0024. See docs/source-audit.md.
.subckt port_at_0024 vdd vin1 vout1 vss
${prefix}1 vdd vin1 vout1 vss ${nmos} ${width}
R2 vout1 vss 10k
R3 vout1 vss 10k
.ends port_at_0024
