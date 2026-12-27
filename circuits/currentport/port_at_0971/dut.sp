* Analog Circuits SKY130, analogtobi_0971. See docs/source-audit.md.
.subckt port_at_0971 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 vin1 vin1 vss vss ${nmos} ${mir}
R3 vout1 vss 10k
R4 vdd vout1 10k
R5 vdd vin1 10k
.ends port_at_0971
