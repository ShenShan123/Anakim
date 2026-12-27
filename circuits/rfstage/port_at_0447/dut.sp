* Analog Circuits SKY130, analogtobi_0447. See docs/source-audit.md.
.subckt port_at_0447 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout1 vss vss ${nmos} ${width}
${prefix}3 vout1 vin1 vss vss ${nmos} ${width}
.ends port_at_0447
