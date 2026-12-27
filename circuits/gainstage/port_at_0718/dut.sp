* Analog Circuits SKY130, analogtobi_0718. See docs/source-audit.md.
.subckt port_at_0718 ib1 ib2 ib3 ib4 vb108 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vb108 ib2 vdd ${pmos} ${mir}
${prefix}2 n10 vin1 ib1 vdd ${pmos} ${mir}
${prefix}3 n10 vin2 ib4 vdd ${pmos} ${mir}
${prefix}4 vout1 vb108 ib3 vdd ${pmos} ${mir}
${prefix}5 vout1 vout1 vss vss ${nmos} ${width}
${prefix}6 n10 n10 vss vss ${nmos} ${width}
R7 ib4 ib3 10k
R8 ib2 ib1 10k
.ends port_at_0718
