* Analog Circuits SKY130, analogtobi_0477. See docs/source-audit.md.
.subckt port_at_0477 ib1 vdd vin1 vout1 vss
${prefix}1 n5 n7 ib1 vdd ${pmos} ${mir}
${prefix}2 vdd n6 vout1 vss ${nmos} ${width}
${prefix}3 vout1 n7 vss vss ${nmos} ${width}
${prefix}4 n5 n7 vss vss ${nmos} ${width}
C5 vss ib1 1p
C6 n5 n6 1p
R7 n7 n5 10k
R8 vin1 n7 10k
R9 n6 vdd 10k
.ends port_at_0477
