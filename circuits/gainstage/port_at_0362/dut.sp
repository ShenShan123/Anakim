* Analog Circuits SKY130, analogtobi_0362. See docs/source-audit.md.
.subckt port_at_0362 ib1 ib2 ib3 ib4 ib5 vb109 vdd vin1 vin2 vout1 vss
${prefix}1 n11 n11 vss vss ${nmos} ${width}
${prefix}2 vout1 n11 vss vss ${nmos} ${width}
${prefix}3 vdd vin1 ib1 vss ${nmos} ${width}
${prefix}4 vdd vin2 ib2 vss ${nmos} ${width}
R5 ib4 n12 10k
R6 n12 ib3 10k
R7 n12 ib1 10k
R8 ib2 n12 10k
${prefix}9 vout1 vb109 ib5 vdd ${pmos} ${mir}
${prefix}10 n11 n12 ib5 vdd ${pmos} ${mir}
${prefix}11 vss vin1 ib3 vdd ${pmos} ${mir}
${prefix}12 vss vin2 ib4 vdd ${pmos} ${mir}
.ends port_at_0362
