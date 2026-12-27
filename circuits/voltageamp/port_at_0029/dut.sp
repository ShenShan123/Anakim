* Analog Circuits SKY130, analogtobi_0029. See docs/source-audit.md.
.subckt port_at_0029 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 ib1 vss ${nmos} ${width}
C2 ib1 vin1 1p
R3 vdd vout1 10k
.ends port_at_0029
