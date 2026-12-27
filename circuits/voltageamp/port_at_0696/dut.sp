* Analog Circuits SKY130, analogtobi_0696. See docs/source-audit.md.
.subckt port_at_0696 vdd vin1 vout1 vss
R1 vout1 vss 10k
${prefix}2 vdd vin1 vout1 vss ${nmos} ${width}
C3 vout1 vss 1p
.ends port_at_0696
