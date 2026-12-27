* Analog Circuits SKY130, analogtobi_0307. See docs/source-audit.md.
.subckt port_at_0307 ib1 ib2 vdd vin1 vout1 vout2 vss
${prefix}1 vdd vout1 ib1 vss ${nmos} ${width}
${prefix}2 vin1 n7 ib1 vss ${nmos} ${width}
${prefix}3 vin1 n7 ib2 vss ${nmos} ${width}
${prefix}4 vdd vout2 ib2 vss ${nmos} ${width}
${prefix}5 vin1 vin1 vdd vdd ${pmos} ${mir}
.ends port_at_0307
