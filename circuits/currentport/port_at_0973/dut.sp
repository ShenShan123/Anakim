* Analog Circuits SKY130, analogtobi_0973. See docs/source-audit.md.
.subckt port_at_0973 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 ib1 ib1 vss vss ${nmos} ${width}
${prefix}2 vin1 ib1 vss vss ${nmos} ${mir}
${prefix}3 ib2 vin1 vss vss ${nmos} ${mir}
${prefix}4 vout1 ib2 vin1 vss ${nmos} ${mir}
R5 vdd vout1 10k
.ends port_at_0973
