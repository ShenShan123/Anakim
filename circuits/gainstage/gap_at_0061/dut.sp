* Analog Circuits SKY130, analogtobi_0061. See docs/source-audit.md.
.subckt gap_at_0061 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n4 vss ${nmos} ${width}
${prefix}2 n4 n4 vss vss ${nmos} ${width}
${prefix}3 vout1 vout1 vdd vdd ${pmos} ${mir}
.ends gap_at_0061
