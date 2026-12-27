* Analog Circuits SKY130, analogtobi_0594. See docs/source-audit.md.
.subckt port_at_0594 ib1 vdd vin1 vout1 vss
${prefix}1 vss n7 vout1 vdd ${pmos} ${mir}
${prefix}2 n7 n8 ib1 vdd ${pmos} ${mir}
${prefix}3 n7 n8 vss vss ${nmos} ${width}
C4 n5 vout1 1p
C5 vss ib1 1p
C6 n6 n8 1p
R7 vdd vout1 10k
R8 n8 n5 10k
R9 n8 n7 10k
R10 vin1 n6 10k
.ends port_at_0594
