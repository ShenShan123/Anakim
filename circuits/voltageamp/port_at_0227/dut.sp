* Analog Circuits SKY130, analogtobi_0227. See docs/source-audit.md.
.subckt port_at_0227 vdd vin1 vout1 vss
${prefix}1 vout1 n4 vin1 vss ${nmos} ${width}
C2 n4 vout1 1p
C3 vss n4 1p
R4 vss vin1 10k
R5 vout1 vdd 10k
.ends port_at_0227
