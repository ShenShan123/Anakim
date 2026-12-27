* Analog Circuits SKY130, analogtobi_0177. See docs/source-audit.md.
.subckt gap_at_0177 vdd vin1 vout1 vss
${prefix}1 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n4 vss vss ${nmos} ${width}
C3 n4 vout1 1p
C4 vin1 n4 1p
.ends gap_at_0177
