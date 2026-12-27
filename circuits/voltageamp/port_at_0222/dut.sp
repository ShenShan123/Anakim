* Analog Circuits SKY130, analogtobi_0222. See docs/source-audit.md.
.subckt port_at_0222 vdd vin1 vout1 vss
R1 vin1 n4 10k
R2 n4 vout1 10k
R3 vout1 vdd 10k
${prefix}4 vout1 n4 vss vss ${nmos} ${width}
.ends port_at_0222
