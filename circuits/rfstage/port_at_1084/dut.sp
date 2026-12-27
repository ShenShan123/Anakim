* Analog Circuits SKY130, analogtobi_1084. See docs/source-audit.md.
.subckt port_at_1084 vb1 vdd vin1 vout1 vss
${prefix}1 n5 vb1 vin1 vss ${nmos} ${width}
${prefix}2 vout1 vin1 vss vss ${nmos} ${width}
R3 vin1 vss 10k
${prefix}4 vout1 n5 vdd vdd ${pmos} ${mir}
${prefix}5 n5 n5 vdd vdd ${pmos} ${mir}
.ends port_at_1084
