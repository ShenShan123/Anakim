* Analog Circuits SKY130, analogtobi_0054. See docs/source-audit.md.
.subckt gap_at_0054 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 n6 vb1 vout1 vss ${nmos} ${width}
${prefix}2 vout1 vb2 vss vss ${nmos} ${width}
${prefix}3 n6 vin1 vdd vdd ${pmos} ${mir}
.ends gap_at_0054
