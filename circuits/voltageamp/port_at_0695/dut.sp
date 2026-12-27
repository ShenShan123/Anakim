* Analog Circuits SKY130, analogtobi_0695. See docs/source-audit.md.
.subckt port_at_0695 vdd vin1 vout1 vss
R1 vdd vout1 10k
${prefix}2 vout1 vin1 vss vss ${nmos} ${width}
C3 vout1 vss 1p
.ends port_at_0695
