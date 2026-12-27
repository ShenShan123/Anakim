* Analog Circuits SKY130, analogtobi_0022. See docs/source-audit.md.
.subckt gap_at_0022 vb1 vdd vin1 vout1 vss
${prefix}1 vss vin1 vout1 vout1 ${pmos} ${width}
${prefix}2 vout1 vb1 vdd vdd ${pmos} ${mir}
.ends gap_at_0022
