* Analog Circuits SKY130, analogtobi_0262. See docs/source-audit.md.
.subckt port_at_0262 vdd vin1 vout1 vss
R1 vdd n4 10k
R2 vin1 vout1 10k
R3 vss vout1 10k
${prefix}4 vdd n4 vout1 vss ${nmos} ${width}
${prefix}5 n4 vin1 vss vss ${nmos} ${mir}
.ends port_at_0262
