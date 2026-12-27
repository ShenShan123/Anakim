* Analog Circuits SKY130, analogtobi_0409. See docs/source-audit.md.
.subckt port_at_0409 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 ib1 vss ${nmos} ${width}
${prefix}2 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}3 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vout1 vdd vdd ${pmos} ${mir}
.ends port_at_0409
