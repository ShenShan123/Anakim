* Analog Circuits SKY130, analogtobi_0009. See docs/source-audit.md.
.subckt gap_at_0009 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vin1 vss vss ${nmos} ${width}
.ends gap_at_0009
