* Analog Circuits SKY130, analogtobi_0677. See docs/source-audit.md.
.subckt port_at_0677 vdd vout1 vss
R1 n4 n3 10k
${prefix}2 n4 n4 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}4 n3 n3 vss vss ${nmos} ${width}
.ends port_at_0677
