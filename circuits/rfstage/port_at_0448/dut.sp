* Analog Circuits SKY130, analogtobi_0448. See docs/source-audit.md.
.subckt port_at_0448 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vss vss ${nmos} ${width}
${prefix}2 vout1 vout1 vss vss ${nmos} ${width}
${prefix}3 vout1 vin1 vdd vdd ${pmos} ${mir}
.ends port_at_0448
