* Analog Circuits SKY130, analogtobi_0478. See docs/source-audit.md.
.subckt port_at_0478 vb1 vdd vin1 vout1 vout2 vss
${prefix}1 vout2 n6 vss vss ${nmos} ${width}
${prefix}2 vout1 vb1 n6 vss ${nmos} ${mir}
R3 n6 vin1 10k
R4 vdd vout2 10k
R5 vdd vout1 10k
.ends port_at_0478
