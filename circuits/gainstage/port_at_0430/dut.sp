* Analog Circuits SKY130, analogtobi_0430. See docs/source-audit.md.
.subckt port_at_0430 ib1 ib2 vcont1 vcont2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vout1 n10 vss ${nmos} ${width}
${prefix}2 vout1 vout2 n10 vss ${nmos} ${mir}
${prefix}3 n10 vcont2 ib2 vss ${nmos} ${mir}
${prefix}4 ib1 vcont1 ib2 vss ${nmos} ${mir}
${prefix}5 vout2 vin2 ib1 vss ${nmos} ${mir}
${prefix}6 vout1 vin1 ib1 vss ${nmos} ${mir}
R7 vdd vout2 10k
R8 vdd vout1 10k
.ends port_at_0430
