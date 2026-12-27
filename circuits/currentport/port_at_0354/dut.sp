* Analog Circuits SKY130, analogtobi_0354. See docs/source-audit.md.
.subckt port_at_0354 vdd vin1 vout1 vss
${prefix}1 vin1 vout1 vss vss ${nmos} ${width}
${prefix}2 n4 vin1 vss vss ${nmos} ${width}
R3 vss vout1 10k
R4 n4 vdd 10k
R5 vin1 vdd 10k
${prefix}6 vout1 n4 vdd vdd ${pmos} ${mir}
.ends port_at_0354
