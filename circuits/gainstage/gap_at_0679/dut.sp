* Analog Circuits SKY130, analogtobi_0679. See docs/source-audit.md.
.subckt gap_at_0679 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vss vss ${nmos} ${width}
${prefix}2 vout1 vout1 vdd vdd ${pmos} ${mir}
.ends gap_at_0679
