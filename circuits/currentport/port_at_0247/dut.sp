* Analog Circuits SKY130, analogtobi_0247. See docs/source-audit.md.
.subckt port_at_0247 vdd vin1 vout1 vss
R1 vss n5 10k
R2 vin1 n5 10k
R3 vdd n4 10k
${prefix}4 vout1 n4 n5 vss ${nmos} ${width}
${prefix}5 n4 vin1 vss vss ${nmos} ${mir}
.ends port_at_0247
