* Analog Circuits SKY130, analogtobi_0223. See docs/source-audit.md.
.subckt port_at_0223 vdd vin1 vout1 vss
R1 n4 vout1 10k
R2 n4 vdd 10k
C3 vout1 vss 1p
${prefix}4 n4 vin1 vss vss ${nmos} ${width}
.ends port_at_0223
