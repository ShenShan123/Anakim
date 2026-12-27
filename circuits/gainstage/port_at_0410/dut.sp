* Analog Circuits SKY130, analogtobi_0410. See docs/source-audit.md.
.subckt port_at_0410 ib1 ib2 ib3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vdd vout2 ib3 vss ${nmos} ${width}
${prefix}2 vdd vout1 ib2 vss ${nmos} ${width}
${prefix}3 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}4 vout2 vin2 ib1 vss ${nmos} ${width}
${prefix}5 vout2 ib3 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 ib2 vdd vdd ${pmos} ${mir}
.ends port_at_0410
