* Analog Circuits SKY130, analogtobi_0063. See docs/source-audit.md.
.subckt gap_at_0063 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n6 vss ${nmos} ${width}
${prefix}2 n6 vb2 vss vss ${nmos} ${width}
${prefix}3 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends gap_at_0063
