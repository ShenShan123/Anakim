* Analog Circuits SKY130, analogtobi_0065. See docs/source-audit.md.
.subckt gap_at_0065 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 n5 vss ${nmos} ${width}
${prefix}2 n5 vin1 vss vss ${nmos} ${width}
${prefix}3 vout1 n5 vdd vdd ${pmos} ${mir}
.ends gap_at_0065
