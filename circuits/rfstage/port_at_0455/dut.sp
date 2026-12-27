* Analog Circuits SKY130, analogtobi_0455. See docs/source-audit.md.
.subckt port_at_0455 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 vin1 vb1 vout1 vdd ${pmos} ${mir}
R3 vdd vout1 10k
.ends port_at_0455
