* Analog Circuits SKY130, analogtobi_0188. See docs/source-audit.md.
.subckt gap_at_0188 vb1 vb2 vb3 vdd vin1 vout1 vss
${prefix}1 vout1 vb3 vdd vdd ${pmos} ${mir}
${prefix}2 vin1 vb2 vss vss ${nmos} ${width}
${prefix}3 vout1 vb1 vin1 vss ${nmos} ${width}
.ends gap_at_0188
