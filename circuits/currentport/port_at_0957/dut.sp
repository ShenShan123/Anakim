* Analog Circuits SKY130, analogtobi_0957. See docs/source-audit.md.
.subckt port_at_0957 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 vin1 vin1 vss vss ${nmos} ${mir}
${prefix}3 vin1 n4 vss vss ${nmos} ${mir}
${prefix}4 n4 n4 vss vss ${nmos} ${mir}
R5 vdd vout1 10k
R6 vdd vin1 10k
R7 vdd n4 10k
.ends port_at_0957
