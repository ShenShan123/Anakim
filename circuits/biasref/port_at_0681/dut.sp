* Analog Circuits SKY130, analogtobi_0681. See docs/source-audit.md.
.subckt port_at_0681 ib1 vdd vout1 vss
${prefix}1 n5 n6 vdd vdd ${pmos} ${width}
${prefix}2 n6 ib1 n5 vdd ${pmos} ${mir}
${prefix}3 n4 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 ib1 n4 vdd ${pmos} ${mir}
R5 vout1 vss 10k
R6 n6 ib1 10k
.ends port_at_0681
