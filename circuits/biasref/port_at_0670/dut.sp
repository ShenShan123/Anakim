* Analog Circuits SKY130, analogtobi_0670. See docs/source-audit.md.
.subckt port_at_0670 ib1 vb1 vdd vout1 vss
${prefix}1 vout1 vb1 vss vss ${nmos} ${width}
${prefix}2 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 ib1 vdd vdd ${pmos} ${mir}
.ends port_at_0670
