* Analog Circuits SKY130, analogtobi_0433. See docs/source-audit.md.
.subckt port_at_0433 ib1 ib2 vcont1 vcont2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vin1 n13 vss ${nmos} ${width}
${prefix}2 vout2 vin2 n13 vss ${nmos} ${mir}
${prefix}3 vout2 n11 n12 vss ${nmos} ${mir}
${prefix}4 vout1 n10 n12 vss ${nmos} ${mir}
${prefix}5 n12 vcont1 ib2 vss ${nmos} ${mir}
${prefix}6 n13 vcont2 ib2 vss ${nmos} ${mir}
${prefix}7 n11 vin1 ib1 vss ${nmos} ${mir}
${prefix}8 n10 vin2 ib1 vss ${nmos} ${mir}
R9 vdd vout2 10k
R10 vdd vout1 10k
R11 vdd n11 10k
R12 vdd n10 10k
.ends port_at_0433
