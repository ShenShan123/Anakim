* Analog Circuits SKY130, analogtobi_0038. See docs/source-audit.md.
.subckt gap_at_0038 vb1 vb2 vb3 vdd vin1 vout1 vss
${prefix}1 vout1 vb2 n7 vdd ${pmos} ${mir}
${prefix}2 n7 vb3 vdd vdd ${pmos} ${mir}
${prefix}3 n8 vin1 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 n8 vss ${nmos} ${width}
.ends gap_at_0038
