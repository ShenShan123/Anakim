* Analog Circuits SKY130, analogtobi_1088. See docs/source-audit.md.
.subckt port_at_1088 vdd vin1 vout1 vss
${prefix}1 n4 vin1 vss vss ${nmos} ${width}
${prefix}2 vout1 vin1 vss vss ${nmos} ${mir}
${prefix}3 vdd n4 vout1 vss ${nmos} ${mir}
R4 n4 vin1 10k
.ends port_at_1088
