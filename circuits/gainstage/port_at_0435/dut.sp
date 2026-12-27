* Analog Circuits SKY130, analogtobi_0435. See docs/source-audit.md.
.subckt port_at_0435 ib1 vcont1 vcont2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vin1 vdd vdd ${pmos} ${mir}
${prefix}5 n9 vcont2 ib1 vss ${nmos} ${width}
${prefix}6 n10 vcont1 ib1 vss ${nmos} ${width}
${prefix}7 vout2 vin2 n9 vss ${nmos} ${width}
${prefix}8 vout1 vin1 n10 vss ${nmos} ${width}
.ends port_at_0435
